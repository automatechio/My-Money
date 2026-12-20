part of 'plan_repository.dart';

extension EntryChanges on PlanRepository {
  Future<List<PlanBranchLimitRecord>> _limits(String id) =>
      (db.select(db.planBranchLimits)..where((l) => l.planId.equals(id))).get();

  Future<Map<String, String>> sharedExpenseBranches(Set<String> periods) async {
    final options = <String, String>{};
    for (final id in periods) {
      final plan = await _editable(id);
      final limits = await _limits(id);
      final names = {
        for (final l in limits)
          if (plan.rulesVersion >= 2 || l.kind != 'save') l.branchId: l.name,
      };
      if (id == periods.first) {
        options.addAll(names);
      } else {
        options.removeWhere((id, name) => names[id] != name);
      }
    }
    return options;
  }

  Future<EntryRecord> _current(LedgerEntry seen) async {
    final row = await (db.select(
      db.entries,
    )..where((e) => e.id.equals(seen.id))).getSingleOrNull();
    if (row == null ||
        row.deletedAt != null ||
        row.updatedAt != seen.updatedAt ||
        row.amount != seen.amount.value ||
        row.kind != seen.kind.sqlValue ||
        row.branchId != seen.branchId ||
        row.containerId != seen.containerId ||
        row.planIncomeId != seen.planIncomeId ||
        row.title != seen.title ||
        row.note != seen.note ||
        row.occurredAt != seen.occurredAt) {
      throw const PlanAbort(ConflictFailure());
    }
    final wallet = await ContainersDao(db).find(row.containerId);
    require(wallet?.isArchived == 0, const ArchivedContainerFailure());
    if (row.planIncomeId != null) {
      await _editable((await _source(row)).planId);
    } else if (row.kind == 'purchase' ||
        row.kind == 'fee' ||
        (row.kind == 'adjustment' && row.amount < 0)) {
      require(
        (await budgetAt(row.occurredAt))?.status != 'closed',
        const ConflictFailure(),
      );
    }
    return row;
  }

  Future<PlanIncomeRecord> _source(EntryRecord e) async {
    final link =
        await (db.select(db.planIncomes)..where(
              (i) => i.id.equals(e.planIncomeId!) & i.entryId.equals(e.id),
            ))
            .getSingle();
    require(link.amount == e.amount, const LedgerIntegrityFailure());
    return link;
  }

  Future<void> _save(EntryRecord row, EntriesCompanion data) async {
    await (db.update(
      db.entries,
    )..where((e) => e.id.equals(row.id))).write(data);
    await BalanceCache(ContainersDao(db)).recompute(row.containerId, now);
  }

  Future<Result<void>> describeEntry(
    LedgerEntry seen,
    String title,
    String? note,
  ) => write(() async {
    final row = await _current(seen);
    require(row.transferGroupId == null);
    require(
      title.trim().isNotEmpty &&
          title.trim().length <= 100 &&
          (note?.length ?? 0) <= 500,
    );
    await _save(
      row,
      EntriesCompanion(
        title: Value(title.trim()),
        note: Value(note),
        updatedAt: Value(now),
      ),
    );
    if (row.reconciliationId != null) {
      await (db.update(db.reconciliations)
            ..where((r) => r.id.equals(row.reconciliationId!)))
          .write(ReconciliationsCompanion(note: Value(note)));
    }
  });

  Future<Result<void>> chooseIncomePeriod(LedgerEntry seen, String? plan) =>
      write(() async {
        final row = await _current(seen);
        if (row.planIncomeId == null) {
          require(plan != null);
          final result = await linkExisting(plan!, row);
          if (result is FailureResult<String>) throw PlanAbort(result.failure);
        } else {
          final result = plan == null
              ? await detachIncome(row.planIncomeId!)
              : await reviseIncome(seen, moveTo: plan);
          if (result is FailureResult<void>) throw PlanAbort(result.failure);
        }
      });

  // The ledger entry and its funding link keep their IDs. Recalculate both
  // periods together, preserving direct allocations when the branch exists.
  Future<Result<void>> reviseIncome(
    LedgerEntry seen, {
    EntryDraft? draft,
    String? moveTo,
  }) => write(() async {
    final row = await _current(seen);
    require(row.planIncomeId != null && (draft != null || moveTo != null));
    final link = await _source(row);
    final dest = await _editable(moveTo ?? link.planId);
    final date = planDate((draft?.occurredAt ?? row.occurredAt).toLocal());
    require(
      date.compareTo(planDate(previousStart(dest))) >= 0 &&
          date.compareTo(dest.periodEnd) <= 0,
    );
    if (link.targetBranchId != null) {
      require(
        (await _limits(dest.id)).any((l) => l.branchId == link.targetBranchId),
      );
    }
    if (draft != null) {
      require(
        row.kind == 'income' &&
            row.reconciliationId == null &&
            draft.amount.value > 0 &&
            draft.title.trim().isNotEmpty &&
            draft.title.trim().length <= 100 &&
            (draft.note?.length ?? 0) <= 500,
      );
      final dao = ContainersDao(db);
      final next = await dao.find(draft.containerId);
      require(next?.isArchived == 0 && next?.currency == 'EGP');
      await _save(
        row,
        EntriesCompanion(
          amount: Value(draft.amount.value),
          title: Value(draft.title.trim()),
          note: Value(draft.note),
          containerId: Value(draft.containerId),
          occurredAt: Value(draft.occurredAt.toUtc()),
          updatedAt: Value(now),
        ),
      );
      if (row.containerId != draft.containerId) {
        await BalanceCache(dao).recompute(draft.containerId, now);
      }
      final old = await dao.find(row.containerId);
      require(
        old!.allowNegative != 0 || old.cachedBalance >= 0,
        const ConflictFailure(),
      );
    }
    if (draft == null) {
      await _save(row, EntriesCompanion(updatedAt: Value(now)));
    }
    await (db.update(db.planIncomes)..where((i) => i.id.equals(link.id))).write(
      PlanIncomesCompanion(
        planId: Value(dest.id),
        amount: Value(draft?.amount.value ?? row.amount),
      ),
    );
    if (dest.id != link.planId) await _calculate(link.planId);
    await _calculate(dest.id, allowDraftOverage: dest.status == 'draft');
    if (dest.status == 'active') await _checkEarlyFunding(dest);
  });

  Future<Result<void>> assignExpenses(
    List<LedgerEntry> entries,
    String branch,
  ) => write(() async {
    require(entries.isNotEmpty);
    final wallets = <String>{};
    final plans = <String, MonthlyPlanRecord>{};
    for (final seen in entries) {
      final row = await _current(seen);
      require(
        (row.kind == 'purchase' || row.kind == 'fee') &&
            row.branchId == null &&
            row.coverage == '{}' &&
            row.installment == null &&
            row.itemExtra == 0,
      );
      final plan = await budgetAt(row.occurredAt);
      require(
        plan?.status == 'active' &&
            (await ContainersDao(db).find(row.containerId))?.currency == 'EGP',
      );
      if (!plans.containsKey(plan!.id)) {
        require(
          (await _limits(plan.id)).any(
            (l) =>
                l.branchId == branch &&
                (plan.rulesVersion >= 2 || l.kind != 'save'),
          ),
        );
        plans[plan.id] = plan;
      }
      wallets.add(row.containerId);
      await (db.update(db.entries)..where((e) => e.id.equals(row.id))).write(
        EntriesCompanion(branchId: Value(branch), updatedAt: Value(now)),
      );
    }
    for (final wallet in wallets) {
      await BalanceCache(ContainersDao(db)).recompute(wallet, now);
    }
    for (final plan in plans.values) {
      await validatePeriod(plan);
    }
  });

  Future<Result<void>> classifyDifference(
    LedgerEntry seen,
    EntryDraft? purchase,
  ) => write(() async {
    final row = await _current(seen);
    require(
      row.reconciliationId != null &&
          row.amount < 0 &&
          row.planIncomeId == null &&
          (row.kind == 'purchase' || row.kind == 'adjustment'),
    );
    final plan = await budgetAt(row.occurredAt);
    require(plan?.status != 'closed');
    final check = await (db.select(
      db.reconciliations,
    )..where((r) => r.id.equals(row.reconciliationId!))).getSingle();
    require(
      check.containerId == row.containerId && check.difference == row.amount,
    );
    if (purchase != null) {
      require(
        purchase.containerId == row.containerId &&
            purchase.amount.value == -row.amount &&
            purchase.occurredAt.isAtSameMomentAs(row.occurredAt) &&
            purchase.title.trim().isNotEmpty &&
            purchase.title.trim().length <= 100 &&
            (purchase.note?.length ?? 0) <= 500 &&
            (await ContainersDao(db).find(row.containerId))?.currency == 'EGP',
      );
      await authorize(
        wallet: row.containerId,
        date: row.occurredAt,
        branch: purchase.branchId,
        amount: purchase.amount,
        coverage: purchase.coverage,
        item: purchase.installment,
        increase: purchase.increase,
        revision: purchase.revision,
        exclude: row.id,
      );
    }
    await _save(
      row,
      EntriesCompanion(
        kind: Value(purchase == null ? 'adjustment' : 'purchase'),
        title: Value(purchase?.title.trim() ?? row.title),
        note: Value(purchase == null ? row.note : purchase.note),
        branchId: Value(purchase?.branchId),
        coverage: Value(encodeCoverage(purchase?.coverage ?? {})),
        installment: Value(purchase?.installment),
        itemExtra: Value(purchase?.increase.value ?? 0),
        updatedAt: Value(now),
      ),
    );
    if (purchase != null) {
      await (db.update(db.reconciliations)..where((r) => r.id.equals(check.id)))
          .write(ReconciliationsCompanion(note: Value(purchase.note)));
    }
    if (plan != null) await validatePeriod(plan);
  });
}
