import 'package:drift/drift.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/ids/id_generator.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/rebalance_strings.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/database/daos/containers_dao.dart';
import 'package:rasid/data/repositories/balance_cache.dart';
import 'package:rasid/data/repositories/ledger_transaction.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/installment.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';
import 'package:rasid/domain/repositories/reconciliation_repository.dart';

final class DriftReconciliationRepository implements ReconciliationRepository {
  DriftReconciliationRepository(
    this.db, {
    this.clock = const SystemAppClock(),
    this.ids = const UuidIdGenerator(),
  }) : dao = ContainersDao(db);
  final AppDatabase db;
  final AppClock clock;
  final IdGenerator ids;
  final ContainersDao dao;
  @override
  Stream<List<BalanceCheck>> history(String id) =>
      (db.select(db.reconciliations)
            ..where((r) => r.containerId.equals(id))
            ..orderBy([(r) => OrderingTerm.desc(r.createdAt)]))
          .watch()
          .map(
            (rows) => [
              for (final row in rows)
                (
                  expected: Money.piastres(row.expectedBalance),
                  actual: Money.piastres(row.actualBalance),
                  difference: Money.piastres(row.difference),
                  date: row.createdAt,
                  reason: ReconciliationReason.values.firstWhere(
                    (r) => r.sqlValue == row.reason,
                  ),
                  note: row.note,
                ),
            ],
          );
  @override
  Future<Result<void>> reconcile(
    String id,
    Money actual,
    ReconciliationReason reason, {
    String? note,
    EntryDraft? purchase,
    String? incomePlan,
    Money? expectedBalance,
  }) => ledgerTransaction<void>(db, () async {
    final wallet = await activeContainer(dao, id);
    if ((actual.isNegative && wallet.allowNegative == 0) ||
        (note?.length ?? 0) > 500) {
      reject(const ValidationFailure());
    }
    final expected = Money.piastres(await dao.balance(id));
    if (expectedBalance != null && expectedBalance != expected) {
      reject(const ConflictFailure());
    }
    final delta = actual - expected;
    if (incomePlan != null && delta.value <= 0) {
      reject(const ValidationFailure());
    }
    final choice = delta.isZero ? ReconciliationReason.checkedOk : reason;
    if (!delta.isZero && choice == ReconciliationReason.checkedOk) {
      reject(const ConflictFailure());
    }
    final forgotten =
        purchase != null || choice == ReconciliationReason.forgottenExpense;
    if (forgotten && !delta.isNegative) reject(const ValidationFailure());
    if (purchase != null &&
        (purchase.containerId != id ||
            purchase.amount != -delta ||
            purchase.title.trim().isEmpty ||
            purchase.title.trim().length > 100 ||
            (purchase.note?.length ?? 0) > 500)) {
      reject(const ConflictFailure());
    }
    final now = clock.nowUtc(), checkId = ids.next();
    await db
        .into(db.reconciliations)
        .insert(
          ReconciliationsCompanion.insert(
            id: checkId,
            containerId: id,
            expectedBalance: expected.value,
            actualBalance: actual.value,
            difference: delta.value,
            reason: choice.sqlValue,
            note: Value(note ?? purchase?.note),
            createdAt: now,
          ),
        );
    if (forgotten) {
      await PlanRepository(db).authorize(
        revision: purchase?.revision,
        increase: purchase?.increase ?? Money.zero,
        wallet: id,
        date: purchase?.occurredAt ?? now,
        branch: purchase?.branchId,
        amount: -delta,
        coverage: purchase?.coverage ?? {},
        item: purchase?.installment,
      );
    }
    if (!delta.isZero) {
      final entryId = ids.next();
      await db
          .into(db.entries)
          .insert(
            EntriesCompanion.insert(
              id: entryId,
              containerId: id,
              kind: forgotten ? 'purchase' : 'adjustment',
              amount: delta.value,
              title:
                  purchase?.title.trim() ?? RebalanceStrings.reasons[choice]!,
              categoryId: Value(purchase?.categoryId),
              branchId: Value(purchase?.branchId),
              coverage: Value(encodeCoverage(purchase?.coverage ?? {})),
              installment: Value(purchase?.installment),
              itemExtra: Value(purchase?.increase.value ?? 0),
              note: Value(purchase?.note ?? note),
              reconciliationId: Value(checkId),
              occurredAt: purchase?.occurredAt.toUtc() ?? now,
              createdAt: now,
              updatedAt: now,
            ),
          );
      if (incomePlan != null) {
        final source = await (db.select(
          db.entries,
        )..where((e) => e.id.equals(entryId))).getSingle();
        final link = await PlanRepository(db).linkExisting(incomePlan, source);
        if (link is FailureResult<String>) reject(link.failure);
      }
      await BalanceCache(dao).recompute(id, now);
    }
    await dao.updateContainer(
      id,
      ContainersCompanion(lastReconciledAt: Value(now), updatedAt: Value(now)),
    );
  });
}
