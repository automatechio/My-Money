part of 'plan_repository.dart';

/// Never update a shared branch while editing a monthly allocation.
extension CustomPlans on PlanRepository {
  Future<List<TemplateRule>> rulesFor(
    String id, {
    bool activeOnly = false,
  }) async {
    final rows =
        await (db.select(db.planBranchLimits).join([
                innerJoin(
                  db.branches,
                  db.branches.id.equalsExp(db.planBranchLimits.branchId),
                ),
              ])
              ..where(
                db.planBranchLimits.planId.equals(id) &
                    (activeOnly
                        ? db.branches.isArchived.equals(0)
                        : const Constant(true)),
              )
              ..orderBy([OrderingTerm.asc(db.planBranchLimits.sortOrder)]))
            .get();
    return rows.map((r) {
      final b = r.readTable(db.branches);
      final l = r.readTable(db.planBranchLimits);
      return TemplateRule(
        b.name,
        BranchKind.values.byName(b.kind),
        LimitMode.values.byName(l.limitMode),
        l.limitValue,
        icon: b.icon,
        color: b.color,
      );
    }).toList();
  }

  Future<Result<void>> addRule(String id, TemplateRule rule) => write(() async {
    final plan = await _editable(id);
    require(rule.valid);
    final active = await (db.select(
      db.branches,
    )..where((b) => b.isArchived.equals(0))).get();
    final existing = active
        .where(
          (b) => b.name.trim().toLowerCase() == rule.name.trim().toLowerCase(),
        )
        .firstOrNull;
    final branch = await _resolveBranch(rule, existing);
    final current =
        await (db.select(db.planBranchLimits)
              ..where((l) => l.planId.equals(id))
              ..orderBy([(l) => OrderingTerm.desc(l.sortOrder)]))
            .get();
    require(!current.any((l) => l.branchId == branch), const ConflictFailure());
    await db
        .into(db.planBranchLimits)
        .insert(
          PlanBranchLimitsCompanion.insert(
            id: db.ids.next(),
            planId: id,
            branchId: branch,
            sortOrder: Value((current.firstOrNull?.sortOrder ?? -1) + 1),
            limitMode: rule.mode.sqlValue,
            limitValue: Value(rule.value),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await _calculate(id, allowDraftOverage: plan.status == 'draft');
  });

  Future<Result<void>> replaceDraft(String id, List<TemplateRule> rules) =>
      write(() async {
        final plan = await _editable(id);
        require(plan.status == 'draft', const ConflictFailure());
        await _applyRules(id, rules);
      });

  Future<void> _applyRules(String id, List<TemplateRule> rules) async {
    require(TemplateRule.validSet(rules));
    final selected = <String>{};
    final current = await (db.select(
      db.planBranchLimits,
    )..where((l) => l.planId.equals(id))).get();
    final active = await (db.select(
      db.branches,
    )..where((b) => b.isArchived.equals(0))).get();
    for (final (index, rule) in rules.indexed) {
      final existing = active
          .where(
            (b) =>
                b.name.trim().toLowerCase() == rule.name.trim().toLowerCase(),
          )
          .firstOrNull;
      final branch = await _resolveBranch(rule, existing);
      selected.add(branch);
      final previous = current.where((l) => l.branchId == branch).firstOrNull;
      if (previous == null) {
        await db
            .into(db.planBranchLimits)
            .insert(
              PlanBranchLimitsCompanion.insert(
                id: db.ids.next(),
                planId: id,
                branchId: branch,
                sortOrder: Value(index),
                limitMode: rule.mode.sqlValue,
                limitValue: Value(rule.value),
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        await (db.update(
          db.planBranchLimits,
        )..where((l) => l.id.equals(previous.id))).write(
          PlanBranchLimitsCompanion(
            sortOrder: Value(index),
            limitMode: Value(rule.mode.sqlValue),
            limitValue: Value(rule.value),
            updatedAt: Value(now),
          ),
        );
      }
    }
    for (final row in current.where((l) => !selected.contains(l.branchId))) {
      await _removeUnused(row);
    }
    await _calculate(id, allowDraftOverage: true);
  }

  Future<String> _resolveBranch(
    TemplateRule rule,
    BranchRecord? existing,
  ) async {
    if (existing != null) {
      require(existing.kind == rule.kind.sqlValue, const ConflictFailure());
      return existing.id;
    }
    final saved = await BranchRepository(db).save(
      name: rule.name,
      kind: rule.kind,
      color: rule.color,
      icon: rule.icon,
      mode: rule.mode,
      value: rule.value,
    );
    return switch (saved) {
      Success<String>(:final value) => value,
      FailureResult<String>(:final failure) => throw PlanAbort(failure),
    };
  }

  Future<void> _removeUnused(PlanBranchLimitRecord row) async {
    final target =
        await (db.select(db.planIncomes)
              ..where(
                (i) =>
                    i.planId.equals(row.planId) &
                    i.targetBranchId.equals(row.branchId),
              )
              ..limit(1))
            .getSingleOrNull();
    final period = await _editable(row.planId);
    final start = DateTime.parse(period.periodStart);
    final end = DateTime.parse(period.periodEnd);
    final used =
        await (db.select(db.entries)
              ..where(
                (e) =>
                    e.branchId.equals(row.branchId) &
                    e.deletedAt.isNull() &
                    e.occurredAt.isBiggerOrEqualValue(
                      start.millisecondsSinceEpoch,
                    ) &
                    e.occurredAt.isSmallerThanValue(
                      DateTime(
                        end.year,
                        end.month,
                        end.day + 1,
                      ).millisecondsSinceEpoch,
                    ),
              )
              ..limit(1))
            .getSingleOrNull();
    require(
      row.carriedIn == 0 && target == null && used == null,
      const ConflictFailure(),
    );
    await (db.delete(
      db.planBranchLimits,
    )..where((l) => l.id.equals(row.id))).go();
  }

  Future<Result<void>> removeBranch(String id, String branch) =>
      write(() async {
        final plan = await _editable(id);
        final limits = await (db.select(
          db.planBranchLimits,
        )..where((l) => l.planId.equals(id))).get();
        require(
          plan.status == 'draft' || limits.length > 1,
          const ConflictFailure(),
        );
        final row = limits.where((l) => l.branchId == branch).firstOrNull;
        if (row == null) throw const PlanAbort(NotFoundFailure());
        await _removeUnused(row);
        await _calculate(id, allowDraftOverage: plan.status == 'draft');
      });
}
