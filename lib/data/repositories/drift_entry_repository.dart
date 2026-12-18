import 'package:drift/drift.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/ids/id_generator.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/database/daos/containers_dao.dart';
import 'package:rasid/data/database/daos/entries_dao.dart';
import 'package:rasid/data/repositories/balance_cache.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/installment.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';

/// Applies signed ledger changes and refreshes affected balances atomically.
final class DriftEntryRepository implements EntryRepository {
  DriftEntryRepository(
    this.db, {
    this.clock = const SystemAppClock(),
    this.ids = const UuidIdGenerator(),
  }) : entries = EntriesDao(db),
       containers = ContainersDao(db);
  final AppDatabase db;
  final AppClock clock;
  final IdGenerator ids;
  final EntriesDao entries;
  final ContainersDao containers;

  @override
  Future<Result<LedgerEntry>> recordPurchase(EntryDraft draft) =>
      _record(draft, EntryKind.purchase);
  @override
  Future<Result<LedgerEntry>> recordIncome(EntryDraft draft) =>
      _record(draft, EntryKind.income);

  bool _valid(EntryDraft draft) =>
      draft.containerId.isNotEmpty &&
      draft.title.trim().isNotEmpty &&
      draft.title.trim().length <= 100 &&
      draft.amount.value > 0 &&
      (draft.note == null || draft.note!.length <= 500);

  int _signed(EntryDraft draft, EntryKind kind) =>
      kind == EntryKind.purchase ? -draft.amount.value : draft.amount.value;

  Future<Result<T>> _write<T>(Future<T> Function() operation) async {
    try {
      return Success(await db.transaction(operation));
    } on _Abort catch (abort) {
      return FailureResult(abort.failure);
    } on BudgetViolation {
      return const FailureResult(ConflictFailure());
    } on RangeError {
      return const FailureResult(ValidationFailure());
    } on Exception {
      return const FailureResult(StorageFailure());
    }
  }

  Future<void> _checkBalances(Map<String, BigInt> deltas) async {
    for (final entry in deltas.entries) {
      final container = await containers.find(entry.key);
      if (container == null) throw const _Abort(NotFoundFailure());
      if (container.isArchived != 0) {
        throw const _Abort(ArchivedContainerFailure());
      }
      final current = await containers.balance(entry.key);
      final result = BigInt.from(current) + entry.value;
      if (!result.isValidInt) throw const _Abort(ValidationFailure());
      if (container.allowNegative == 0 && result.isNegative) {
        final required = -entry.value;
        if (!required.isValidInt || required.isNegative) {
          throw const _Abort(ValidationFailure());
        }
        throw _Abort(
          InsufficientFundsFailure(
            containerName: container.name,
            available: Money.piastres(current),
            requiredAmount: Money.fromExactPiastres(required),
          ),
        );
      }
    }
  }

  Future<void> _refresh(Iterable<String> ids, DateTime updatedAt) async {
    for (final id in ids) {
      await BalanceCache(containers).recompute(id, updatedAt);
    }
  }

  Future<LedgerEntry> _required(String id) async {
    final row = await entries.findIncludingDeleted(id);
    if (row == null) throw const _Abort(NotFoundFailure());
    return mapLedgerEntry(row);
  }

  Future<void> _checkIndependent(LedgerEntry entry) async {
    if (entry.kind == EntryKind.opening ||
        entry.kind == EntryKind.transferIn ||
        entry.kind == EntryKind.transferOut ||
        entry.transferGroupId != null ||
        entry.planIncomeId != null ||
        entry.reconciliationId != null ||
        await entries.hasPlanLink(entry.id)) {
      throw const _Abort(ConflictFailure());
    }
  }

  Future<void> _authorize(EntryDraft draft, {String? exclude}) =>
      PlanRepository(db).authorize(
        revision: draft.revision,
        increase: draft.increase,
        wallet: draft.containerId,
        date: draft.occurredAt,
        branch: draft.branchId,
        amount: draft.amount,
        coverage: draft.coverage,
        item: draft.installment,
        exclude: exclude,
      );

  Future<void> _checkOld(LedgerEntry entry) async {
    final repo = PlanRepository(db);
    final plan = await repo.budgetAt(entry.occurredAt);
    if ((plan?.rulesVersion ?? 0) >= 2) {
      if (plan!.status == 'closed') throw const BudgetViolation();
      (await repo.book(plan)).check();
    }
  }

  Future<Result<LedgerEntry>> _record(EntryDraft draft, EntryKind kind) =>
      _write(() async {
        if (!_valid(draft)) throw const _Abort(ValidationFailure());
        if (kind == EntryKind.purchase) await _authorize(draft);
        final amount = _signed(draft, kind);
        await _checkBalances({draft.containerId: BigInt.from(amount)});
        final id = draft.requestId ?? ids.next();
        final now = clock.nowUtc();
        await entries.insert(
          EntriesCompanion.insert(
            id: id,
            containerId: draft.containerId,
            kind: kind.sqlValue,
            amount: amount,
            title: draft.title.trim(),
            categoryId: Value(draft.categoryId),
            branchId: Value(draft.branchId),
            coverage: Value(encodeCoverage(draft.coverage)),
            installment: Value(draft.installment),
            itemExtra: Value(draft.increase.value),
            note: Value(draft.note),
            occurredAt: draft.occurredAt.toUtc(),
            createdAt: now,
            updatedAt: now,
          ),
        );
        await _refresh([draft.containerId], now);
        return _required(id);
      });

  @override
  Future<Result<LedgerEntry>> edit(String id, EntryDraft draft) => _write(
    () async {
      if (!_valid(draft)) throw const _Abort(ValidationFailure());
      final old = await _required(id);
      await _checkIndependent(old);
      if (old.deletedAt != null ||
          (old.kind != EntryKind.purchase && old.kind != EntryKind.income)) {
        throw const _Abort(ConflictFailure());
      }
      if (old.kind == EntryKind.purchase) await _authorize(draft, exclude: id);
      final amount = _signed(draft, old.kind);
      final deltas = <String, BigInt>{
        old.containerId: -BigInt.from(old.amount.value),
      };
      deltas[draft.containerId] =
          (deltas[draft.containerId] ?? BigInt.zero) + BigInt.from(amount);
      await _checkBalances(deltas);
      final now = clock.nowUtc();
      await entries.update(
        id,
        EntriesCompanion(
          containerId: Value(draft.containerId),
          amount: Value(amount),
          title: Value(draft.title.trim()),
          categoryId: Value(draft.categoryId),
          branchId: Value(draft.branchId),
          coverage: Value(encodeCoverage(draft.coverage)),
          installment: Value(draft.installment),
          itemExtra: Value(draft.increase.value),
          note: Value(draft.note),
          occurredAt: Value(draft.occurredAt.toUtc()),
          updatedAt: Value(now),
        ),
      );
      await _checkOld(old);
      await _refresh(deltas.keys, now);
      return _required(id);
    },
  );

  @override
  Future<Result<void>> softDelete(String id) => _setDeleted(id, deleted: true);
  @override
  Future<Result<void>> restore(String id) => _setDeleted(id, deleted: false);

  Future<Result<void>> _setDeleted(String id, {required bool deleted}) =>
      _write(() async {
        final entry = await _required(id);
        await _checkIndependent(entry);
        final delta = entry.deletedAt == null
            ? (deleted ? -BigInt.from(entry.amount.value) : BigInt.zero)
            : (deleted ? BigInt.zero : BigInt.from(entry.amount.value));
        await _checkBalances({entry.containerId: delta});
        if ((entry.deletedAt != null) == deleted) return;
        if (!deleted && entry.kind == EntryKind.purchase) {
          final original = (await entries.findIncludingDeleted(id))!;
          if (original.coverage != '{}') {
            // Restoring an explicit transfer of targets still requires a valid donor.
            await PlanRepository(db).authorize(
              wallet: entry.containerId,
              date: entry.occurredAt,
              branch: entry.branchId,
              amount: entry.amount.abs(),
              coverage: decodeCoverage(original.coverage),
              item: original.installment,
              increase: Money.piastres(original.itemExtra),
            );
          }
        }
        final now = clock.nowUtc();
        await entries.update(
          id,
          EntriesCompanion(
            deletedAt: Value(deleted ? now : null),
            updatedAt: Value(now),
          ),
        );
        await _checkOld(entry);
        await _refresh([entry.containerId], now);
      });

  @override
  Stream<List<EntryLogRow>> watchContainerPage(
    String containerId, {
    int page = 0,
  }) => entries
      .watchContainerPage(containerId, page)
      .map(
        (rows) => rows
            .map(
              (row) => EntryLogRow(
                entry: mapLedgerEntry(row.$1),
                runningBalance: Money.piastres(row.$2),
              ),
            )
            .toList(growable: false),
      );
}

LedgerEntry mapLedgerEntry(EntryRecord row) => LedgerEntry(
  id: row.id,
  containerId: row.containerId,
  kind: EntryKind.values.firstWhere((kind) => kind.sqlValue == row.kind),
  amount: Money.piastres(row.amount),
  title: row.title,
  occurredAt: row.occurredAt,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
  deletedAt: row.deletedAt,
  categoryId: row.categoryId,
  branchId: row.branchId,
  note: row.note,
  transferGroupId: row.transferGroupId,
  planIncomeId: row.planIncomeId,
  reconciliationId: row.reconciliationId,
  attachmentPath: row.attachmentPath,
);

final class _Abort implements Exception {
  const _Abort(this.failure);
  final AppFailure failure;
}
