import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';

import '../../fixtures/fake_id_generator.dart';

void main() {
  late AppDatabase db;
  late DriftContainerRepository repository;
  const wallet = ContainerDetails(
    name: 'Wallet',
    icon: 'wallet',
    color: '#123456',
    type: ContainerType.cash,
  );
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftContainerRepository(
      db,
      clock: FixedAppClock(DateTime.utc(2026, 12, 7)),
    );
  });
  tearDown(() async {
    expect(await db.integrityChecks(), {
      'balances': 0,
      'opening': 0,
      'transfers': 0,
    });
    await db.close();
  });

  test(
    'opening read and combined edit use the ledger and roll back on failure',
    () async {
      final created = (await repository.create(
        wallet,
        const Money.piastres(1000),
      ) as Success<MoneyContainer>).value;
      const renamed = ContainerDetails(
        name: 'Renamed',
        icon: 'wallet',
        color: '#123456',
        type: ContainerType.cash,
      );
      expect(
        (await repository.getOpeningAmount(
          created.id,
        ) as Success<Money>).value.value,
        1000,
      );
      await db.customStatement(
        "CREATE TRIGGER reject_opening_update BEFORE UPDATE OF amount ON entries BEGIN SELECT RAISE(ABORT, 'test'); END",
      );
      final failed = await repository.editWithOpening(
        created.id,
        renamed,
        const Money.piastres(2000),
      );
      expect(
        (failed as FailureResult<MoneyContainer>).failure,
        isA<StorageFailure>(),
      );
      expect(
        (await repository.watchOne(created.id).first)!.details.name,
        'Wallet',
      );
      expect(
        (await repository.getOpeningAmount(
          created.id,
        ) as Success<Money>).value.value,
        1000,
      );
      await db.customStatement('DROP TRIGGER reject_opening_update');
      final changed = await repository.editWithOpening(
        created.id,
        renamed,
        const Money.piastres(2000),
      );
      expect((changed as Success<MoneyContainer>).value.balance.value, 2000);
      expect(changed.value.details.name, 'Renamed');
    },
  );

  test('create stores one opening entry and derives the cache', () async {
    final result = await repository.create(
      wallet,
      const Money.piastres(100000),
    );
    final container = (result as Success<MoneyContainer>).value;
    expect(container.balance.value, 100000);
    final entries = await db.select(db.entries).get();
    expect(entries, hasLength(1));
    expect(entries.single.kind, 'opening');
    expect(entries.single.amount, 100000);
    expect(container.createdAt, DateTime.utc(2026, 12, 7));
  });

  test(
    'failure inserting the opening entry rolls back the container',
    () async {
      final first = DriftContainerRepository(
        db,
        ids: FakeIdGenerator(['a', 'entry']),
      );
      final second = DriftContainerRepository(
        db,
        ids: FakeIdGenerator(['b', 'entry']),
      );
      expect(
        await first.create(wallet, Money.zero),
        isA<Success<MoneyContainer>>(),
      );
      const other = ContainerDetails(
        name: 'Other',
        icon: 'other',
        color: '#123456',
        type: ContainerType.bank,
      );
      final result = await second.create(other, Money.zero);
      expect(
        (result as FailureResult<MoneyContainer>).failure,
        isA<StorageFailure>(),
      );
      expect((await db.select(db.containers).get()).map((row) => row.id), [
        'a',
      ]);
    },
  );

  test('case-insensitive uniqueness includes concurrent creates', () async {
    const duplicate = ContainerDetails(
      name: ' wALLeT ',
      icon: 'wallet',
      color: '#123456',
      type: ContainerType.cash,
    );
    final results = await Future.wait([
      repository.create(wallet, Money.zero),
      repository.create(duplicate, Money.zero),
    ]);
    expect(results.whereType<Success<MoneyContainer>>(), hasLength(1));
    final failure = results
        .whereType<FailureResult<MoneyContainer>>()
        .single
        .failure;
    expect(failure, isA<DuplicateContainerNameFailure>());
  });

  test(
    'archive requires an explicit decision and restore checks name',
    () async {
      final original = (await repository.create(
        wallet,
        const Money.piastres(1000),
      ) as Success<MoneyContainer>).value;
      final blocked = await repository.archive(original.id);
      expect((blocked as FailureResult<void>).failure, isA<ConflictFailure>());
      expect(
        await repository.archive(
          original.id,
          decision: ArchiveDecision.retainBalance,
        ),
        isA<Success<void>>(),
      );
      final replacement = await repository.create(wallet, Money.zero);
      expect(replacement, isA<Success<MoneyContainer>>());
      expect(
        (await repository.restore(original.id) as FailureResult<void>).failure,
        isA<DuplicateContainerNameFailure>(),
      );
      await repository.archive(
        (replacement as Success<MoneyContainer>).value.id,
      );
      expect(await repository.restore(original.id), isA<Success<void>>());
      expect(
        (await repository.watchOne(original.id).first)!.balance.value,
        1000,
      );
    },
  );

  test(
    'net worth excludes archived and excluded containers per currency',
    () async {
      final visible = (await repository.create(
        wallet,
        const Money.piastres(500),
      ) as Success<MoneyContainer>).value;
      const excluded = ContainerDetails(
        name: 'Excluded',
        icon: 'wallet',
        color: '#123456',
        type: ContainerType.cash,
        includeInTotal: false,
      );
      const dollars = ContainerDetails(
        name: 'USD',
        icon: 'wallet',
        color: '#123456',
        type: ContainerType.bank,
        currency: 'USD',
      );
      await repository.create(excluded, const Money.piastres(999));
      await repository.create(dollars, const Money.piastres(250));
      final totals = await repository.watchNetWorth().first;
      expect(totals['EGP']!.value, 500);
      expect(totals['USD']!.value, 250);
      await repository.archive(
        visible.id,
        decision: ArchiveDecision.retainBalance,
      );
      final after = await repository.watchNetWorth().first;
      expect(after.containsKey('EGP'), isFalse);
      expect(after['USD']!.value, 250);
    },
  );

  test(
    'changing opening entry recomputes balance and rejects negative outcomes',
    () async {
      final container = (await repository.create(
        wallet,
        const Money.piastres(100),
      ) as Success<MoneyContainer>).value;
      await db.transaction(() async {
        await db.customStatement(
          "INSERT INTO entries (id,container_id,kind,amount,title,occurred_at,created_at,updated_at) VALUES ('purchase',?,'purchase',-50,'test',0,0,0)",
          [container.id],
        );
        await db.customStatement(
          'UPDATE containers SET cached_balance = 50 WHERE id = ?',
          [container.id],
        );
      });
      final changed = await repository.changeOpeningAmount(
        container.id,
        const Money.piastres(200),
      );
      expect((changed as Success<MoneyContainer>).value.balance.value, 150);
      final failed = await repository.changeOpeningAmount(
        container.id,
        const Money.piastres(25),
      );
      expect(
        (failed as FailureResult<MoneyContainer>).failure,
        isA<ValidationFailure>(),
      );
      expect(
        (await repository.watchOne(container.id).first)!.balance.value,
        150,
      );
    },
  );

  test(
    'reorder validates the complete active list and updates the stream',
    () async {
      final a = (await repository.create(
        wallet,
        Money.zero,
      ) as Success<MoneyContainer>).value;
      const other = ContainerDetails(
        name: 'Bank',
        icon: 'bank',
        color: '#123456',
        type: ContainerType.bank,
      );
      final b = (await repository.create(
        other,
        Money.zero,
      ) as Success<MoneyContainer>).value;
      expect(await repository.reorder([b.id, a.id]), isA<Success<void>>());
      expect((await repository.watchActive().first).map((c) => c.id), [
        b.id,
        a.id,
      ]);
      expect(
        (await repository.reorder([a.id, a.id]) as FailureResult<void>).failure,
        isA<ValidationFailure>(),
      );
      expect((await repository.watchActive().first).map((c) => c.id), [
        b.id,
        a.id,
      ]);
    },
  );
  test('metadata editing checks duplicates and preserves the ledger', () async {
    final original = (await repository.create(
      wallet,
      const Money.piastres(110),
    ) as Success<MoneyContainer>).value;
    const bank = ContainerDetails(
      name: 'Bank',
      icon: 'bank',
      color: '#654321',
      type: ContainerType.bank,
    );
    final other = (await repository.create(
      bank,
      Money.zero,
    ) as Success<MoneyContainer>).value;
    expect(
      (await repository.edit(
        other.id,
        wallet,
      ) as FailureResult<MoneyContainer>).failure,
      isA<DuplicateContainerNameFailure>(),
    );
    const edited = ContainerDetails(
      name: 'Everyday Wallet',
      icon: 'wallet',
      color: '#123456',
      type: ContainerType.cash,
      description: 'Cash',
      includeInTotal: false,
    );
    final result = await repository.edit(original.id, edited);
    expect(
      (result as Success<MoneyContainer>).value.details.name,
      'Everyday Wallet',
    );
    expect(result.value.balance.value, 110);
    expect((await db.select(db.entries).get()).length, 2);
    expect((await repository.watchNetWorth().first)['EGP']!.value, 0);
  });

  test('negative openings require permission and cannot disable it on a negative balance', () async {
    expect(
      (await repository.create(
        wallet,
        const Money.piastres(-100),
      ) as FailureResult<MoneyContainer>).failure,
      isA<ValidationFailure>(),
    );
    const credit = ContainerDetails(
      name: 'Credit',
      icon: 'card',
      color: '#123456',
      type: ContainerType.card,
      allowNegative: true,
    );
    final created = (await repository.create(
      credit,
      const Money.piastres(-100),
    ) as Success<MoneyContainer>).value;
    const noNegative = ContainerDetails(
      name: 'Credit',
      icon: 'card',
      color: '#123456',
      type: ContainerType.card,
    );
    expect(
      (await repository.edit(
        created.id,
        noNegative,
      ) as FailureResult<MoneyContainer>).failure,
      isA<ValidationFailure>(),
    );
    expect((await repository.watchOne(created.id).first)!.balance.value, -100);
  });

  test('missing containers return typed failures', () async {
    expect(
      (await repository.archive('missing') as FailureResult<void>).failure,
      isA<NotFoundFailure>(),
    );
    expect(
      (await repository.changeOpeningAmount(
        'missing',
        Money.zero,
      ) as FailureResult<MoneyContainer>).failure,
      isA<NotFoundFailure>(),
    );
    expect(await repository.watchOne('missing').first, isNull);
  });

  test(
    'active and net worth streams update after a transaction commits',
    () async {
      final initial = Completer<void>();
      final activeChanged = Completer<List<MoneyContainer>>();
      var initialSeen = false;
      final subscription = repository.watchActive().listen((rows) {
        if (!initialSeen) {
          initialSeen = true;
          initial.complete();
        } else if (!activeChanged.isCompleted) {
          activeChanged.complete(rows);
        }
      });
      try {
        await initial.future.timeout(const Duration(seconds: 5));
        final worthChanged = Completer<Map<String, Money>>();
        final worthInitial = Completer<void>();
        final worthSubscription = repository.watchNetWorth().listen((totals) {
          if (!worthInitial.isCompleted) {
            worthInitial.complete();
          } else if (!worthChanged.isCompleted) {
            worthChanged.complete(totals);
          }
        });
        try {
          await worthInitial.future.timeout(const Duration(seconds: 5));
          await repository.create(wallet, const Money.piastres(100));
          final rows = await activeChanged.future.timeout(
            const Duration(seconds: 5),
          );
          expect(rows.single.balance.value, 100);
          final totals = await worthChanged.future.timeout(
            const Duration(seconds: 5),
          );
          expect(totals['EGP']!.value, 100);
        } finally {
          await worthSubscription.cancel();
        }
      } finally {
        await subscription.cancel();
      }
    },
  );
}
