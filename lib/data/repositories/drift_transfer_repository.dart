import 'package:drift/drift.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/ids/id_generator.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/transfer_strings.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/database/daos/containers_dao.dart';
import 'package:rasid/data/repositories/balance_cache.dart';
import 'package:rasid/data/repositories/ledger_transaction.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/installment.dart';
import 'package:rasid/domain/repositories/transfer_repository.dart';

typedef _Group = ({EntryRecord debit, EntryRecord credit, EntryRecord? fee});

final class DriftTransferRepository implements TransferRepository {
  DriftTransferRepository(
    this.db, {
    this.clock = const SystemAppClock(),
    this.ids = const UuidIdGenerator(),
  }) : dao = ContainersDao(db);
  final AppDatabase db;
  final ContainersDao dao;
  final AppClock clock;
  final IdGenerator ids;
  @override
  Stream<Map<String, String>> savingsFor(String id) => db
      .customSelect(
        '''
        SELECT l.branch_id AS id, l.name FROM plan_branch_limits l
        JOIN monthly_plans p ON p.id=l.plan_id
        WHERE p.status='active' AND p.rules_version=1 AND l.kind='save' AND l.linked_container_id=?
        UNION ALL
        SELECT id,name FROM branches WHERE kind='save' AND is_archived=0
        AND linked_container_id=? AND NOT EXISTS(SELECT 1 FROM monthly_plans WHERE status='active')
      ''',
        variables: [Variable.withString(id), Variable.withString(id)],
        readsFrom: {db.branches, db.monthlyPlans, db.planBranchLimits},
      )
      .watch()
      .map(
        (rows) => {
          for (final r in rows) r.read<String>('id'): r.read<String>('name'),
        },
      );
  @override
  Future<Result<String>> create(
    TransferDraft draft, {
    bool archiveSource = false,
  }) => ledgerTransaction(
    db,
    () => _save(ids.next(), draft, archiveSource: archiveSource),
  );
  @override
  Future<Result<String>> edit(String id, TransferDraft draft) =>
      ledgerTransaction(
        db,
        () async => _save(id, draft, old: await _group(id)),
      );
  @override
  Future<Result<String>> softDelete(String id) => _toggle(id, true);
  @override
  Future<Result<String>> restore(String id) => _toggle(id, false);
  @override
  Future<Result<TransferDraft>> load(String id) =>
      ledgerTransaction(db, () async {
        final g = await _group(id);
        return TransferDraft(
          from: g.debit.containerId,
          to: g.credit.containerId,
          amount: Money.piastres(g.credit.amount),
          date: g.credit.occurredAt,
          fee: Money.piastres(-(g.fee?.amount ?? 0)),
          note: g.credit.note,
          savingsId: g.credit.branchId,
        );
      });

  Future<_Group> _group(String id) async {
    final rows = await (db.select(
      db.entries,
    )..where((e) => e.transferGroupId.equals(id))).get();
    if (rows.isEmpty) reject(const NotFoundFailure());
    final byKind = {for (final r in rows) r.kind: r};
    final debit = byKind['transfer_out'],
        credit = byKind['transfer_in'],
        fee = byKind['fee'];
    if (debit == null ||
        credit == null ||
        debit.containerId == credit.containerId ||
        credit.amount <= 0 ||
        debit.amount != -credit.amount ||
        debit.deletedAt != credit.deletedAt ||
        rows.length != (fee == null ? 2 : 3) ||
        (fee != null &&
            (fee.amount >= 0 ||
                (fee.deletedAt == debit.deletedAt &&
                    fee.containerId != debit.containerId)))) {
      reject(const TransferIntegrityFailure());
    }
    // A fee removed by an edit stays soft-deleted, even after undoing a later deletion.
    return (
      debit: debit,
      credit: credit,
      fee: fee?.deletedAt == debit.deletedAt ? fee : null,
    );
  }

  Future<void> _refresh(Set<String> affected, DateTime now) async {
    for (final id in affected) {
      final c = await activeContainer(dao, id);
      if (c.allowNegative == 0 && await dao.balance(id) < 0) {
        reject(const ConflictFailure());
      }
      await BalanceCache(dao).recompute(id, now);
    }
  }

  Future<String> _save(
    String id,
    TransferDraft d, {
    _Group? old,
    bool archiveSource = false,
  }) async {
    if (old?.debit.deletedAt != null) reject(const ConflictFailure());
    if (d.from == d.to) reject(const InvalidTransferFailure.sameContainer());
    if (d.amount.value <= 0) {
      reject(const InvalidTransferFailure.nonPositiveAmount());
    }
    if (d.fee.isNegative) reject(const InvalidTransferFailure.negativeFee());
    final source = await activeContainer(dao, d.from),
        target = await activeContainer(dao, d.to);
    if (source.currency != target.currency || (d.note?.length ?? 0) > 500) {
      reject(const ValidationFailure());
    }
    if (d.savingsId != null) {
      final candidates = await savingsFor(d.to).first;
      if (!candidates.containsKey(d.savingsId)) {
        reject(const ValidationFailure());
      }
    }
    final now = clock.nowUtc();
    final affected = {d.from, d.to};
    if (old != null) {
      affected.addAll([old.credit.containerId, old.debit.containerId]);
      await (db.update(db.entries)
            ..where((e) => e.transferGroupId.equals(id) & e.deletedAt.isNull()))
          .write(EntriesCompanion(deletedAt: Value(now)));
    }
    final available = Money.piastres(await dao.balance(d.from));
    final required = d.amount + d.fee;
    if (source.allowNegative == 0 && available.compareTo(required) < 0) {
      reject(
        InsufficientFundsFailure(
          containerName: source.name,
          available: available,
          requiredAmount: required,
        ),
      );
    }
    if (archiveSource && required != available) reject(const ConflictFailure());
    Future<void> write(
      EntryRecord? row,
      String container,
      String kind,
      Money amount,
      String title, {
      String? branch,
    }) async {
      final entry = EntriesCompanion.insert(
        id: row?.id ?? ids.next(),
        containerId: container,
        kind: kind,
        amount: amount.value,
        title: title,
        note: Value(d.note),
        branchId: Value(branch),
        coverage: Value(kind == 'fee' ? encodeCoverage(d.coverage) : '{}'),
        transferGroupId: Value(id),
        occurredAt: d.date.toUtc(),
        createdAt: row?.createdAt ?? now,
        updatedAt: now,
        deletedAt: const Value(null),
      );
      if (row == null) {
        await db.into(db.entries).insert(entry);
      } else {
        await dao.updateEntry(row.id, entry);
      }
    }

    await write(
      old?.debit,
      d.from,
      'transfer_out',
      -d.amount,
      '${TransferStrings.outgoing} ${target.name}',
    );
    await write(
      old?.credit,
      d.to,
      'transfer_in',
      d.amount,
      '${TransferStrings.incoming} ${source.name}',
      branch: d.savingsId,
    );
    if (!d.fee.isZero) {
      final previousFee = old == null
          ? null
          : await (db.select(db.entries)..where(
                  (e) => e.transferGroupId.equals(id) & e.kind.equals('fee'),
                ))
                .getSingleOrNull();
      await PlanRepository(db).authorize(
        revision: d.revision,
        wallet: d.from,
        date: d.date,
        branch: d.feeBranch,
        amount: d.fee,
        coverage: d.coverage,
        exclude: previousFee?.id,
      );
      await write(
        previousFee,
        d.from,
        'fee',
        -d.fee,
        TransferStrings.feeTitle,
        branch: d.feeBranch,
      );
    }
    await _validateFee(old?.fee);
    await _refresh(affected, now);
    if (archiveSource) {
      await dao.updateContainer(
        d.from,
        ContainersCompanion(
          isArchived: const Value(1),
          archivedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    }
    return id;
  }

  Future<void> _validateFee(EntryRecord? fee) async {
    if (fee == null) return;
    final plans = PlanRepository(db);
    final plan = await plans.budgetAt(fee.occurredAt);
    if ((plan?.rulesVersion ?? 0) >= 2) {
      if (plan!.status == 'closed') throw const BudgetViolation();
      (await plans.book(plan)).check();
    }
  }

  Future<Result<String>> _toggle(String id, bool deleted) => ledgerTransaction(
    db,
    () async {
      final group = await _group(id);
      if ((group.debit.deletedAt != null) == deleted) return id;
      final now = clock.nowUtc();
      final entries = [group.credit, group.debit, ?group.fee];
      var stamp = now;
      if (deleted && group.fee == null) {
        final retired =
            await (db.select(db.entries)..where(
                  (e) => e.transferGroupId.equals(id) & e.kind.equals('fee'),
                ))
                .getSingleOrNull();
        if (retired?.deletedAt?.millisecondsSinceEpoch ==
            now.millisecondsSinceEpoch) {
          stamp = now.add(const Duration(milliseconds: 1));
        }
      }
      for (final row in entries) {
        await dao.updateEntry(
          row.id,
          EntriesCompanion(
            deletedAt: Value(deleted ? stamp : null),
            updatedAt: Value(now),
          ),
        );
      }
      await _validateFee(group.fee);
      await _refresh({group.debit.containerId, group.credit.containerId}, now);
      return id;
    },
  );
}
