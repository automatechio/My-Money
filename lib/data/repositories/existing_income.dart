part of 'plan_repository.dart';

/// The picker and the transaction use the same eligibility rules. Matching
/// the original amount guards against a stale selection after a ledger edit.
extension ExistingIncome on PlanRepository {
  SimpleSelectStatement<$EntriesTable, EntryRecord> _eligible(
    DateTime first,
    DateTime end,
    String wallet,
  ) {
    final start = DateTime(first.year, first.month - 1, first.day);
    final next = DateTime(end.year, end.month, end.day + 1);
    return db.select(db.entries)
      ..where(
        (e) =>
            e.containerId.equals(wallet) &
            e.deletedAt.isNull() &
            e.planIncomeId.isNull() &
            e.branchId.isNull() &
            e.amount.isBiggerThanValue(0) &
            e.occurredAt.isBiggerOrEqualValue(start.millisecondsSinceEpoch) &
            e.occurredAt.isSmallerThanValue(next.millisecondsSinceEpoch) &
            ((e.kind.equals('income') & e.reconciliationId.isNull()) |
                (e.kind.equals('adjustment') & e.reconciliationId.isNotNull())),
      )
      ..orderBy([(e) => OrderingTerm.desc(e.occurredAt)]);
  }

  Stream<List<EntryRecord>> periodSources(
    DateTime first,
    DateTime end,
    String wallet,
  ) => _eligible(first, end, wallet).watch();

  Stream<List<EntryRecord>> sources(String planId, String wallet) async* {
    final plan = await _editable(planId);
    yield* periodSources(
      DateTime.parse(plan.periodStart),
      DateTime.parse(plan.periodEnd),
      wallet,
    );
  }

  Future<Result<String>> linkExisting(
    String id,
    EntryRecord source, {
    String? target,
  }) => write(() async {
    final plan = await _editable(id);
    final wallet = await ContainersDao(db).find(source.containerId);
    require(
      wallet != null && wallet.isArchived == 0 && wallet.currency == 'EGP',
      const ArchivedContainerFailure(),
    );
    final row = await (_eligible(
      DateTime.parse(plan.periodStart),
      DateTime.parse(plan.periodEnd),
      source.containerId,
    )..where((e) => e.id.equals(source.id))).getSingleOrNull();
    if (row == null ||
        row.amount != source.amount ||
        row.updatedAt != source.updatedAt) {
      throw const PlanAbort(ConflictFailure());
    }
    if (row.kind == 'adjustment') {
      final match =
          await (db.select(db.reconciliations)..where(
                (r) =>
                    r.id.equals(row.reconciliationId!) &
                    r.containerId.equals(row.containerId) &
                    r.difference.equals(row.amount),
              ))
              .getSingleOrNull();
      require(match != null, const LedgerIntegrityFailure());
    }
    final link = db.ids.next();
    await db
        .into(db.planIncomes)
        .insert(
          PlanIncomesCompanion.insert(
            id: link,
            planId: id,
            entryId: row.id,
            amount: row.amount,
            distribution: Value(target == null ? 'by_plan' : 'single_branch'),
            targetBranchId: Value(target),
            createdAt: now,
          ),
        );
    final changed =
        await (db.update(
          db.entries,
        )..where((e) => e.id.equals(row.id) & e.planIncomeId.isNull())).write(
          EntriesCompanion(planIncomeId: Value(link), updatedAt: Value(now)),
        );
    require(changed == 1, const ConflictFailure());
    await _calculate(id);
    if (plan.status == 'active') await _checkEarlyFunding(plan);
    return link;
  });

  Future<Result<void>> detachIncome(String link) => write(() async {
    final income = await (db.select(
      db.planIncomes,
    )..where((i) => i.id.equals(link))).getSingleOrNull();
    if (income == null) throw const PlanAbort(NotFoundFailure());
    final plan = await _editable(income.planId);
    final changed =
        await (db.update(db.entries)..where(
              (e) =>
                  e.id.equals(income.entryId) &
                  e.planIncomeId.equals(link) &
                  e.deletedAt.isNull(),
            ))
            .write(
              EntriesCompanion(
                planIncomeId: const Value(null),
                updatedAt: Value(now),
              ),
            );
    require(changed == 1, const LedgerIntegrityFailure());
    await (db.delete(db.planIncomes)..where((i) => i.id.equals(link))).go();
    await _calculate(plan.id, allowDraftOverage: plan.status == 'draft');
  });
}
