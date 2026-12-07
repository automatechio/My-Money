import 'dart:async';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/data/repositories/drift_entry_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';

import '../../fixtures/fake_id_generator.dart';

void main() {
  late AppDatabase db;
  late DriftContainerRepository containers;
  late DriftEntryRepository entries;
  const wallet = ContainerDetails(
    name: 'Wallet',
    icon: 'wallet',
    color: '#123456',
    type: ContainerType.cash,
  );
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    containers = DriftContainerRepository(
      db,
      clock: FixedAppClock(DateTime.utc(2026, 12, 7)),
    );
    entries = DriftEntryRepository(db);
  });
  tearDown(() async {
    expect(await db.integrityChecks(), {
      'balances': 0,
      'opening': 0,
      'transfers': 0,
    });
    await db.close();
  });
  EntryDraft draft(String containerId, int piastres, {DateTime? occurredAt}) =>
      EntryDraft(
        containerId: containerId,
        amount: Money.piastres(piastres),
        title: 'Entry',
        occurredAt: occurredAt ?? DateTime.utc(2026, 12, 7),
      );

  test('50 deterministic entries preserve the ledger balance', () async {
    final container = (await containers.create(
      wallet,
      const Money.piastres(1000000),
    ) as Success<MoneyContainer>).value;
    final rng = Random(42);
    var expected = 1000000;
    for (var i = 0; i < 50; i++) {
      final amount = rng.nextInt(1000) + 1;
      final purchase = i.isEven;
      final result = purchase
          ? await entries.recordPurchase(draft(container.id, amount))
          : await entries.recordIncome(draft(container.id, amount));
      expect(result, isA<Success<LedgerEntry>>());
      expected += purchase ? -amount : amount;
      expect(await db.integrityChecks(), {
        'balances': 0,
        'opening': 0,
        'transfers': 0,
      });
    }
    expect(
      (await containers.watchOne(container.id).first)!.balance.value,
      expected,
    );
    final page = await entries.watchContainerPage(container.id).first;
    expect(page, hasLength(50));
    expect(
      (await entries.watchContainerPage(container.id, page: 1).first),
      hasLength(1),
    );
  });

  test(
    'insufficient funds reports the exact available and required amounts',
    () async {
      final container = (await containers.create(
        wallet,
        const Money.piastres(5000),
      ) as Success<MoneyContainer>).value;
      final failure =
          (await entries.recordPurchase(
                draft(container.id, 8000),
              ) as FailureResult<LedgerEntry>).failure
              as InsufficientFundsFailure;
      expect(failure.containerName, 'Wallet');
      expect(failure.available.value, 5000);
      expect(failure.requiredAmount.value, 8000);
      expect(
        (await containers.watchOne(container.id).first)!.balance.value,
        5000,
      );
    },
  );

  test(
    'edit between containers moves the signed entry and both balances',
    () async {
      final source = (await containers.create(
        wallet,
        const Money.piastres(500),
      ) as Success<MoneyContainer>).value;
      const bank = ContainerDetails(
        name: 'Bank',
        icon: 'bank',
        color: '#123456',
        type: ContainerType.bank,
      );
      final target = (await containers.create(
        bank,
        const Money.piastres(1000),
      ) as Success<MoneyContainer>).value;
      final purchase = (await entries.recordPurchase(
        draft(source.id, 200),
      ) as Success<LedgerEntry>).value;
      final moved = await entries.edit(purchase.id, draft(target.id, 400));
      expect((moved as Success<LedgerEntry>).value.amount.value, -400);
      expect((await containers.watchOne(source.id).first)!.balance.value, 500);
      expect((await containers.watchOne(target.id).first)!.balance.value, 600);
      final failed = await entries.edit(purchase.id, draft(source.id, 700));
      expect(
        (failed as FailureResult<LedgerEntry>).failure,
        isA<InsufficientFundsFailure>(),
      );
      expect((await containers.watchOne(target.id).first)!.balance.value, 600);
      expect((await containers.watchOne(source.id).first)!.balance.value, 500);
    },
  );

  test(
    'delete and restore are idempotent and update the live balance',
    () async {
      final container = (await containers.create(
        wallet,
        const Money.piastres(1000),
      ) as Success<MoneyContainer>).value;
      final purchase = (await entries.recordPurchase(
        draft(container.id, 300),
      ) as Success<LedgerEntry>).value;
      expect(await entries.softDelete(purchase.id), isA<Success<void>>());
      expect(await entries.softDelete(purchase.id), isA<Success<void>>());
      expect(
        (await containers.watchOne(container.id).first)!.balance.value,
        1000,
      );
      expect(await entries.restore(purchase.id), isA<Success<void>>());
      expect(await entries.restore(purchase.id), isA<Success<void>>());
      expect(
        (await containers.watchOne(container.id).first)!.balance.value,
        700,
      );
    },
  );

  test('cannot delete income if doing so overdraws a container', () async {
    final container = (await containers.create(
      wallet,
      Money.zero,
    ) as Success<MoneyContainer>).value;
    final income = (await entries.recordIncome(
      draft(container.id, 1000),
    ) as Success<LedgerEntry>).value;
    await entries.recordPurchase(draft(container.id, 700));
    final failure =
        (await entries.softDelete(income.id) as FailureResult<void>).failure
            as InsufficientFundsFailure;
    expect(failure.available.value, 300);
    expect(failure.requiredAmount.value, 1000);
  });

  test('duplicate entry ID rolls back without changing balance', () async {
    final container = (await containers.create(
      wallet,
      const Money.piastres(1000),
    ) as Success<MoneyContainer>).value;
    final opening = (await db.select(db.entries).get()).single;
    final failing = DriftEntryRepository(
      db,
      ids: FakeIdGenerator([opening.id]),
    );
    expect(
      (await failing.recordPurchase(
        draft(container.id, 200),
      ) as FailureResult<LedgerEntry>).failure,
      isA<StorageFailure>(),
    );
    expect(
      (await containers.watchOne(container.id).first)!.balance.value,
      1000,
    );
  });

  test(
    'archived containers and opening entries reject independent changes',
    () async {
      final container = (await containers.create(
        wallet,
        Money.zero,
      ) as Success<MoneyContainer>).value;
      final opening = (await db.select(db.entries).get()).single;
      expect(
        (await entries.softDelete(opening.id) as FailureResult<void>).failure,
        isA<ConflictFailure>(),
      );
      await containers.archive(container.id);
      expect(
        (await entries.recordIncome(
          draft(container.id, 10),
        ) as FailureResult<LedgerEntry>).failure,
        isA<ArchivedContainerFailure>(),
      );
    },
  );

  test(
    'window paging includes older entries before limiting results',
    () async {
      final container = (await containers.create(
        wallet,
        Money.zero,
      ) as Success<MoneyContainer>).value;
      final tie = DateTime.utc(2027);
      final sequential = DriftEntryRepository(
        db,
        ids: FakeIdGenerator([
          for (var i = 0; i < 60; i++) 'id-${i.toString().padLeft(2, '0')}',
        ]),
      );
      for (var i = 0; i < 60; i++) {
        expect(
          await sequential.recordIncome(
            draft(container.id, 1, occurredAt: tie),
          ),
          isA<Success<LedgerEntry>>(),
        );
      }
      final page0 = await sequential.watchContainerPage(container.id).first;
      final page1 = await sequential
          .watchContainerPage(container.id, page: 1)
          .first;
      expect(page0.first.entry.id, 'id-59');
      expect(page0.first.runningBalance.value, 60);
      expect(page0.last.entry.id, 'id-10');
      expect(page0.last.runningBalance.value, 11);
      expect(page1.first.entry.id, 'id-09');
      expect(page1.first.runningBalance.value, 10);
      final backdated = DriftEntryRepository(
        db,
        ids: FakeIdGenerator(['backdated']),
      );
      await backdated.recordIncome(
        draft(
          container.id,
          4,
          occurredAt: tie.subtract(const Duration(days: 1)),
        ),
      );
      final updated = await backdated.watchContainerPage(container.id).first;
      expect(updated.first.runningBalance.value, 64);
    },
  );

  test(
    'linked transfer sides and fees cannot be changed independently',
    () async {
      final source = (await containers.create(
        wallet,
        const Money.piastres(500),
      ) as Success<MoneyContainer>).value;
      const bank = ContainerDetails(
        name: 'Bank',
        icon: 'bank',
        color: '#123456',
        type: ContainerType.bank,
      );
      final target = (await containers.create(
        bank,
        Money.zero,
      ) as Success<MoneyContainer>).value;
      await db.transaction(() async {
        await db.customStatement(
          "INSERT INTO entries (id,container_id,kind,amount,title,occurred_at,created_at,updated_at,transfer_group_id) VALUES ('out',?,'transfer_out',-100,'Out',0,0,0,'group')",
          [source.id],
        );
        await db.customStatement(
          "INSERT INTO entries (id,container_id,kind,amount,title,occurred_at,created_at,updated_at,transfer_group_id) VALUES ('in',?,'transfer_in',100,'In',0,0,0,'group')",
          [target.id],
        );
        await db.customStatement(
          "INSERT INTO entries (id,container_id,kind,amount,title,occurred_at,created_at,updated_at,transfer_group_id) VALUES ('fee',?,'fee',-10,'Fee',0,0,0,'group')",
          [source.id],
        );
        await db.customStatement(
          'UPDATE containers SET cached_balance = 390 WHERE id = ?',
          [source.id],
        );
        await db.customStatement(
          'UPDATE containers SET cached_balance = 100 WHERE id = ?',
          [target.id],
        );
      });
      for (final id in ['out', 'in', 'fee']) {
        expect(
          (await entries.softDelete(id) as FailureResult<void>).failure,
          isA<ConflictFailure>(),
        );
        expect(
          (await entries.edit(
            id,
            draft(source.id, 1),
          ) as FailureResult<LedgerEntry>).failure,
          isA<ConflictFailure>(),
        );
        expect(
          (await entries.restore(id) as FailureResult<void>).failure,
          isA<ConflictFailure>(),
        );
      }
    },
  );

  test(
    'plan-linked income is protected even when only the reverse link exists',
    () async {
      final container = (await containers.create(
        wallet,
        Money.zero,
      ) as Success<MoneyContainer>).value;
      final income = (await entries.recordIncome(
        draft(container.id, 200),
      ) as Success<LedgerEntry>).value;
      await db.customStatement(
        "INSERT INTO monthly_plans (id,period_start,period_end,created_at,updated_at) VALUES ('p','2026-12-01','2026-12-31',0,0)",
      );
      await db.customStatement(
        "INSERT INTO plan_incomes (id,plan_id,entry_id,amount,created_at) VALUES ('pi','p',?,200,0)",
        [income.id],
      );
      expect(
        (await entries.softDelete(income.id) as FailureResult<void>).failure,
        isA<ConflictFailure>(),
      );
      expect(
        (await entries.edit(
          income.id,
          draft(container.id, 100),
        ) as FailureResult<LedgerEntry>).failure,
        isA<ConflictFailure>(),
      );
    },
  );

  test(
    'failed second cache update rolls back an entry move and the first cache',
    () async {
      final source = (await containers.create(
        wallet,
        const Money.piastres(500),
      ) as Success<MoneyContainer>).value;
      const bank = ContainerDetails(
        name: 'Bank',
        icon: 'bank',
        color: '#123456',
        type: ContainerType.bank,
      );
      final target = (await containers.create(
        bank,
        const Money.piastres(1000),
      ) as Success<MoneyContainer>).value;
      final purchase = (await entries.recordPurchase(
        draft(source.id, 200),
      ) as Success<LedgerEntry>).value;
      await db.customStatement(
        "CREATE TEMP TRIGGER fail_second BEFORE UPDATE OF cached_balance ON containers WHEN NEW.name = 'Bank' BEGIN SELECT RAISE(ABORT, 'test failure'); END",
      );
      expect(
        (await entries.edit(
          purchase.id,
          draft(target.id, 400),
        ) as FailureResult<LedgerEntry>).failure,
        isA<StorageFailure>(),
      );
      expect((await containers.watchOne(source.id).first)!.balance.value, 300);
      expect((await containers.watchOne(target.id).first)!.balance.value, 1000);
      expect(
        (await entries.watchContainerPage(source.id).first).any(
          (row) => row.entry.id == purchase.id,
        ),
        isTrue,
      );
    },
  );
  test(
    'restoring a purchase is rejected if the available balance has changed',
    () async {
      final container = (await containers.create(
        wallet,
        const Money.piastres(1000),
      ) as Success<MoneyContainer>).value;
      final first = (await entries.recordPurchase(
        draft(container.id, 800),
      ) as Success<LedgerEntry>).value;
      await entries.softDelete(first.id);
      await entries.recordPurchase(draft(container.id, 500));
      final failure =
          (await entries.restore(first.id) as FailureResult<void>).failure
              as InsufficientFundsFailure;
      expect(failure.available.value, 500);
      expect(failure.requiredAmount.value, 800);
      expect(
        (await containers.watchOne(container.id).first)!.balance.value,
        500,
      );
      expect(
        (await entries.watchContainerPage(container.id).first).any(
          (row) => row.entry.id == first.id,
        ),
        isFalse,
      );
    },
  );

  test(
    'entries tied to reconciliation cannot be edited or removed independently',
    () async {
      final container = (await containers.create(
        wallet,
        const Money.piastres(500),
      ) as Success<MoneyContainer>).value;
      final purchase = (await entries.recordPurchase(
        draft(container.id, 100),
      ) as Success<LedgerEntry>).value;
      await db.customStatement(
        "INSERT INTO reconciliations (id,container_id,expected_balance,actual_balance,difference,reason,created_at) VALUES ('r',?,500,400,-100,'forgotten_expense',0)",
        [container.id],
      );
      await db.customStatement(
        "UPDATE entries SET reconciliation_id = 'r' WHERE id = ?",
        [purchase.id],
      );
      expect(
        (await entries.softDelete(purchase.id) as FailureResult<void>).failure,
        isA<ConflictFailure>(),
      );
      expect(
        (await entries.edit(
          purchase.id,
          draft(container.id, 50),
        ) as FailureResult<LedgerEntry>).failure,
        isA<ConflictFailure>(),
      );
    },
  );

  test(
    'entry and affected container receive the same update timestamp',
    () async {
      final container = (await containers.create(
        wallet,
        Money.zero,
      ) as Success<MoneyContainer>).value;
      final now = DateTime.utc(2030, 1, 2);
      final timed = DriftEntryRepository(db, clock: FixedAppClock(now));
      final result = await timed.recordIncome(draft(container.id, 25));
      expect((result as Success<LedgerEntry>).value.updatedAt, now);
      expect((await containers.watchOne(container.id).first)!.updatedAt, now);
    },
  );
  test('entry pages update after a committed write', () async {
    final container = (await containers.create(
      wallet,
      Money.zero,
    ) as Success<MoneyContainer>).value;
    final initial = Completer<void>();
    final changed = Completer<List<EntryLogRow>>();
    final subscription = entries.watchContainerPage(container.id).listen((
      rows,
    ) {
      if (!initial.isCompleted) {
        initial.complete();
      } else if (!changed.isCompleted) {
        changed.complete(rows);
      }
    });
    try {
      await initial.future.timeout(const Duration(seconds: 5));
      final recorded = (await entries.recordIncome(
        draft(container.id, 40),
      ) as Success<LedgerEntry>).value;
      final rows = await changed.future.timeout(const Duration(seconds: 5));
      expect(rows.any((row) => row.entry.id == recorded.id), isTrue);
    } finally {
      await subscription.cancel();
    }
  });

  test('archived containers block deleting entries until restored', () async {
    final container = (await containers.create(
      wallet,
      const Money.piastres(100),
    ) as Success<MoneyContainer>).value;
    final purchase = (await entries.recordPurchase(
      draft(container.id, 50),
    ) as Success<LedgerEntry>).value;
    await containers.archive(
      container.id,
      decision: ArchiveDecision.retainBalance,
    );
    expect(
      (await entries.softDelete(purchase.id) as FailureResult<void>).failure,
      isA<ArchivedContainerFailure>(),
    );
    await containers.restore(container.id);
    expect(await entries.softDelete(purchase.id), isA<Success<void>>());
  });

  test(
    'containers permitting negatives accept purchases beyond their balance',
    () async {
      const credit = ContainerDetails(
        name: 'Credit',
        icon: 'card',
        color: '#123456',
        type: ContainerType.card,
        allowNegative: true,
      );
      final container = (await containers.create(
        credit,
        Money.zero,
      ) as Success<MoneyContainer>).value;
      final result = await entries.recordPurchase(draft(container.id, 500));
      expect((result as Success<LedgerEntry>).value.amount.value, -500);
      expect(
        (await containers.watchOne(container.id).first)!.balance.value,
        -500,
      );
    },
  );
}
