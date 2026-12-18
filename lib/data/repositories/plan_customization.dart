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
      final l = r.readTable(db.planBranchLimits);
      return TemplateRule(
        l.name,
        BranchKind.values.byName(l.kind),
        LimitMode.values.byName(l.limitMode),
        l.limitValue,
        sourceId: l.branchId,
        schedule: Installment.encode(
          Installment.decode(l.schedule),
          fresh: true,
        ),
        sumItems: l.sumItems == 1,
        monthEndRule: l.monthEndRule,
        linkedContainerId: l.linkedContainerId,
        alertAtBp: l.alertAtBp,
        icon: l.icon,
        color: l.color,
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
    final identity = await (db.select(
      db.branches,
    )..where((b) => b.id.equals(branch))).getSingle();
    final snapshot = _identity(rule, identity);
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
            name: snapshot.name,
            icon: snapshot.icon,
            color: snapshot.color,
            kind: snapshot.kind,
            monthEndRule: snapshot.monthEndRule,
            alertAtBp: snapshot.alertAtBp,
            linkedContainerId: snapshot.linkedContainerId,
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
        require(
          plan.status == 'draft' ||
              (plan.rulesVersion == 3 && rules.isNotEmpty),
          const ConflictFailure(),
        );
        await _applyRules(id, rules);
      });

  Future<void> _applyRules(String id, List<TemplateRule> rules) async {
    require(TemplateRule.validSet(rules));
    final period = await _editable(id);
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
      final identity = await (db.select(
        db.branches,
      )..where((b) => b.id.equals(branch))).getSingle();
      final snapshot = _identity(rule, identity);
      require(selected.add(branch), const ConflictFailure());
      require(
        period.rulesVersion >= 2 || rule.schedule == '[]' && !rule.sumItems,
      );
      final items = Installment.decode(rule.schedule);
      final target = rule.sumItems
          ? dueTotal(
              items,
              DateTime.parse(period.periodStart),
              DateTime.parse(period.periodEnd),
            ).value
          : rule.value;
      final previous = current.where((l) => l.branchId == branch).firstOrNull;
      if (previous == null) {
        await db
            .into(db.planBranchLimits)
            .insert(
              PlanBranchLimitsCompanion.insert(
                id: db.ids.next(),
                name: snapshot.name,
                icon: snapshot.icon,
                color: snapshot.color,
                kind: snapshot.kind,
                monthEndRule: snapshot.monthEndRule,
                alertAtBp: snapshot.alertAtBp,
                linkedContainerId: snapshot.linkedContainerId,
                planId: id,
                branchId: branch,
                sortOrder: Value(index),
                schedule: Value(Installment.encode(items, fresh: true)),
                sumItems: Value(rule.sumItems ? 1 : 0),
                limitMode: rule.sumItems ? 'fixed' : rule.mode.sqlValue,
                limitValue: Value(target),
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
            schedule: Value(Installment.encode(items, fresh: true)),
            sumItems: Value(rule.sumItems ? 1 : 0),
            name: snapshot.name,
            icon: snapshot.icon,
            color: snapshot.color,
            kind: snapshot.kind,
            monthEndRule: snapshot.monthEndRule,
            alertAtBp: snapshot.alertAtBp,
            linkedContainerId: snapshot.linkedContainerId,
            limitMode: Value(rule.sumItems ? 'fixed' : rule.mode.sqlValue),
            limitValue: Value(target),
            updatedAt: Value(now),
          ),
        );
      }
    }
    for (final row in current.where((l) => !selected.contains(l.branchId))) {
      await _removeUnused(row);
    }
    await _calculate(id, allowDraftOverage: period.status == 'draft');
  }

  PlanBranchLimitsCompanion _identity(
    TemplateRule rule,
    BranchRecord identity,
  ) {
    final custom = rule.alertAtBp != null;
    final end = rule.monthEndRule ?? identity.monthEndRule;
    final link = custom ? rule.linkedContainerId : identity.linkedContainerId;
    require(
      MonthEndRule.values.any((r) => r.sqlValue == end) &&
          (end != 'move_to_savings' || link != null),
    );
    require(
      !custom ||
          (rule.alertAtBp! > 0 &&
              rule.alertAtBp! <= 10000 &&
              rule.icon.isNotEmpty &&
              rule.color.isNotEmpty),
    );
    return PlanBranchLimitsCompanion(
      name: Value(custom ? rule.name : identity.name),
      icon: Value(rule.icon),
      color: Value(rule.color),
      kind: Value(rule.kind.sqlValue),
      monthEndRule: Value(rule.monthEndRule ?? identity.monthEndRule),
      alertAtBp: Value(rule.alertAtBp ?? identity.alertAtBp),
      linkedContainerId: Value(
        custom ? rule.linkedContainerId : identity.linkedContainerId,
      ),
    );
  }

  Future<Result<void>> editSettings(
    PlanBranchLimitRecord original, {
    required String name,
    required String icon,
    required String color,
    required int alert,
    required MonthEndRule rule,
    required String? linked,
    required LimitMode mode,
    required int? value,
  }) => write(() async {
    final plan = await _editable(original.planId);
    require(
      mode == LimitMode.remainder
          ? value == null
          : value != null &&
                value >= 0 &&
                (mode != LimitMode.percent || value <= 10000),
    );
    final rows = await (db.select(
      db.planBranchLimits,
    )..where((l) => l.planId.equals(plan.id))).get();
    require(
      original.sumItems == 0 ||
          mode == LimitMode.fixed && original.limitValue == value,
    );
    require(rows.contains(original), const ConflictFailure());
    require(
      name.trim().isNotEmpty &&
          name.trim().length <= 25 &&
          icon.isNotEmpty &&
          color.isNotEmpty &&
          alert >= 1 &&
          alert <= 10000,
    );
    require(
      !rows.any(
        (r) =>
            r.id != original.id &&
            r.name.trim().toLowerCase() == name.trim().toLowerCase(),
      ),
      const ConflictFailure(),
    );
    require(rule != MonthEndRule.moveToSavings || linked != null);
    if (linked != null) {
      final wallet = await ContainersDao(db).find(linked);
      require(
        wallet != null && wallet.isArchived == 0 && wallet.currency == 'EGP',
      );
    }
    await (db.update(
      db.planBranchLimits,
    )..where((l) => l.id.equals(original.id))).write(
      PlanBranchLimitsCompanion(
        name: Value(name.trim()),
        icon: Value(icon),
        color: Value(color),
        alertAtBp: Value(alert),
        monthEndRule: Value(rule.sqlValue),
        linkedContainerId: Value(linked),
        limitMode: Value(mode.sqlValue),
        limitValue: Value(value),
        updatedAt: Value(now),
      ),
    );
    await _calculate(plan.id, allowDraftOverage: plan.status == 'draft');
  });

  Future<String> _resolveBranch(
    TemplateRule rule,
    BranchRecord? existing,
  ) async {
    if (rule.sourceId != null) {
      final source = await (db.select(
        db.branches,
      )..where((b) => b.id.equals(rule.sourceId!))).getSingleOrNull();
      if (source != null) return source.id;
    }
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
      row.carrySpec == null &&
          row.carriedIn == 0 &&
          target == null &&
          used == null,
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
