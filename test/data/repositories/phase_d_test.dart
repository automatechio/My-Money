// ignore_for_file: deprecated_member_use
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/backup_repository.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/data/repositories/drift_entry_repository.dart';
import 'package:rasid/data/repositories/drift_transfer_repository.dart';
import 'package:rasid/data/repositories/pending_purchases.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/installment.dart';
import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';
import 'package:rasid/domain/repositories/transfer_repository.dart';
import 'package:rasid/features/entries/coverage_dialog.dart';

void main() {
  late AppDatabase db;
  late PlanRepository repo;
  late String id, wallet, food, rent;
  final date = DateTime(2026, 12, 12);
  Future<Result<String>> pay(int amount, {String? target}) => repo.addIncome(
    id,
    containerId: wallet,
    amount: Money.piastres(amount),
    label: 'Salary',
    date: date,
    target: target,
  );

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = PlanRepository(db);
    wallet = (await DriftContainerRepository(db).create(
      const ContainerDetails(
        name: 'Wallet',
        icon: 'wallet',
        color: '#123456',
        type: ContainerType.cash,
      ),
      Money.zero,
    ) as Success<MoneyContainer>).value.id;
    // Exercise the original v2 coverage contract on historical records.
    id = (await repo.create(
      date,
      advisory: false,
      rules: const [
        TemplateRule('Daily', BranchKind.spend, LimitMode.fixed, 40000),
        TemplateRule('Home', BranchKind.spend, LimitMode.fixed, 30000),
        TemplateRule('Nest', BranchKind.save, LimitMode.remainder, null),
      ],
    ) as Success<String>).value;
    final rows = await repo.limits(id).first;
    food = rows.first.branchId;
    rent = rows[1].branchId;
    expect(await pay(100000), isA<Success<String>>());
    expect(await repo.activate(id), isA<Success<void>>());
  });
  tearDown(() async {
    expect(await db.planLimitIssues(), 0);
    expect((await db.integrityChecks())['balances'], 0);
    await db.close();
  });
  Money m(int n) => Money.piastres(n);
  Future<BudgetBook> book() async => repo.book((await repo.budgetAt(date))!);
  EntryDraft buy(
    int n, {
    String? target,
    Map<String, Money> donors = const {},
    String? item,
    String? key,
    String? revision,
    Money increase = Money.zero,
  }) => EntryDraft(
    containerId: wallet,
    amount: m(n),
    title: 'Purchase',
    occurredAt: date,
    branchId: target ?? food,
    coverage: donors,
    installment: item,
    requestId: key,
    revision: revision,
    increase: increase,
  );
  Future<int> balance() async => (await db.select(db.containers).get())
      .firstWhere((w) => w.id == wallet)
      .cachedBalance;
  test('unassigned credit is explicit, closed plans reject mutations and preserve spending', () async {
    final ledger = DriftEntryRepository(db);
    final nest = (await book()).slots.values.singleWhere((s) => s.saving).id;
    expect(
      await repo.editLimit(id, nest, LimitMode.fixed, 20000),
      isA<Success<void>>(),
    );
    expect(await ledger.recordPurchase(buy(50000)), isA<FailureResult<void>>());
    final result = await ledger.recordPurchase(
      buy(50000, donors: {'': m(10000)}),
    ) as Success<LedgerEntry>;
    expect((await book()).unassigned, Money.zero);
    final totals = budgetTotals(
      await repo.watchUsage(id).first,
      m(100000),
      Money.zero,
    );
    expect(totals.left, m(50000));
    expect(totals.available, Money.zero);
    await db.customStatement(
      "UPDATE monthly_plans SET status='closed' WHERE id=?",
      [id],
    );
    expect(
      await ledger.edit(result.value.id, buy(10)),
      isA<FailureResult<void>>(),
    );
    expect(
      await ledger.softDelete(result.value.id),
      isA<FailureResult<void>>(),
    );
    expect(await balance(), 50000);
  });
  test(
    'unposted drafts keep no stale authorization or balance impact',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      const pending = PendingPurchases();
      await pending.save(buy(50000, key: 'draft', donors: {rent: m(10000)}));
      final d = (await pending.load()).single;
      expect(d.amount, m(50000));
      expect(d.coverage, isEmpty);
      expect(await balance(), 100000);
      await pending.remove('draft');
      expect(await pending.load(), isEmpty);
    },
  );
  test('explicit item increase consumes free funds before another branch and reverses', () async {
    final ledger = DriftEntryRepository(db);
    final item = Installment(
      id: 'net',
      name: 'Internet',
      amount: m(35000),
      anchor: date,
      every: 1,
    );
    expect(
      await repo.saveSchedule((await repo.limits(id).first).first, [
        item,
      ], false),
      isA<Success<void>>(),
    );
    final revision = (await book()).revision;
    expect(
      await ledger.recordPurchase(buy(100, target: rent)),
      isA<Success<void>>(),
    );
    final donors = {rent: m(10000)};
    expect(
      await ledger.recordPurchase(
        buy(
          50000,
          item: 'net',
          increase: m(15000),
          donors: donors,
          revision: revision,
        ),
      ),
      isA<FailureResult<void>>(),
    );
    final result = await ledger.recordPurchase(
      buy(50000, item: 'net', increase: m(15000), donors: donors),
    ) as Success<LedgerEntry>;
    final slot = (await book()).slots[food]!;
    expect(slot.free, Money.zero);
    expect(slot.target(item), m(50000));
    expect(slot.outstanding(item), Money.zero);
    expect((await book()).slots[rent]!.remaining, m(19900));
    expect(await ledger.softDelete(result.value.id), isA<Success<void>>());
    expect((await book()).slots[food]!.target(item), m(35000));
  });
  test('failed balance update rolls back both expense and donors', () async {
    await db.customStatement(
      "CREATE TRIGGER fail_balance BEFORE UPDATE ON containers BEGIN SELECT RAISE(ABORT,'rollback'); END",
    );
    expect(
      await DriftEntryRepository(db)
          .recordPurchase(buy(50000, donors: {rent: m(10000)})),
      isA<FailureResult<void>>(),
    );
    expect(await balance(), 100000);
    expect((await book()).slots[rent]!.remaining, m(30000));
  });
  testWidgets('coverage dialog cancellation leaves the ledger untouched', (
    tester,
  ) async {
    Allocation? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () async {
                  result = await chooseCoverage(
                    context,
                    ref,
                    amount: m(50000),
                    date: date,
                    branch: food,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Shortfall'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(await balance(), 100000);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '100');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(result?.donors.values.single, m(10000));
  });
  test('one piastre, exact boundary, spent 350 then 100 and concurrent stale confirmations', () async {
    final ledger = DriftEntryRepository(db);
    expect(await ledger.recordPurchase(buy(40001)), isA<FailureResult<void>>());
    expect(await ledger.recordPurchase(buy(40000)), isA<Success<void>>());
    final e = (await db.select(db.entries).get()).singleWhere(
      (x) => x.kind == 'purchase',
    );
    expect(await ledger.edit(e.id, buy(35000)), isA<Success<void>>());
    final responses = await Future.wait([
      for (var i = 0; i < 2; i++)
        ledger.recordPurchase(buy(10000, donors: {rent: m(5000)})),
    ]);
    expect(responses.whereType<Success<LedgerEntry>>(), hasLength(1));
    expect(await balance(), 55000);
    expect((await book()).slots[rent]!.remaining, m(25000));
  });
  test('split gap conserves total, edit/delete/restore and backup', () async {
    final ledger = DriftEntryRepository(db);
    final nest = (await book()).slots.values.singleWhere((s) => s.saving).id;
    for (final invalid in [
      <String, Money>{},
      {rent: m(9999)},
      {food: m(10000)},
      {rent: m(10001)},
    ]) {
      expect(
        await ledger.recordPurchase(buy(50000, donors: invalid)),
        isA<FailureResult<void>>(),
      );
    }
    expect(await balance(), 100000);
    final d = buy(
      50000,
      donors: {rent: m(6000), nest: m(4000)},
      key: 'attempt',
    );
    expect(await ledger.recordPurchase(d), isA<Success<void>>());
    expect(await ledger.recordPurchase(d), isA<FailureResult<void>>());
    final rows = await repo.watchUsage(id).first;
    expect(rows.last.progress.progressBp, 8666);
    expect(sumMoney(rows.map((r) => r.limit)), m(100000));
    expect(rows.first.slot!.remaining, Money.zero);
    expect(await balance(), 50000);
    final backup = BackupRepository(db);
    await backup.restore(await backup.export());
    expect((await book()).slots[rent]!.remaining, m(24000));
    expect(
      await ledger.edit('attempt', buy(50000, donors: {rent: m(10000)})),
      isA<Success<void>>(),
    );
    expect((await book()).slots[rent]!.remaining, m(20000));
    expect(await ledger.softDelete('attempt'), isA<Success<void>>());
    expect(await balance(), 100000);
    expect(await ledger.restore('attempt'), isA<Success<void>>());
    expect(await ledger.softDelete('attempt'), isA<Success<void>>());
    expect(
      await ledger.recordPurchase(buy(30000, target: rent)),
      isA<Success<void>>(),
    );
    expect(await ledger.restore('attempt'), isA<FailureResult<void>>());
    expect(await balance(), 70000);
  });
  test('savings start funded and internal transfers do not count twice, fees require coverage', () async {
    final nest = (await book()).slots.values.singleWhere((s) => s.saving).id;
    expect((await repo.watchUsage(id).first).last.progress.progressBp, 10000);
    expect(
      await DriftEntryRepository(db).recordPurchase(buy(3000, target: nest)),
      isA<Success<void>>(),
    );
    final to = (await DriftContainerRepository(db).create(
      const ContainerDetails(
        name: 'Two',
        icon: 'wallet',
        color: '#123456',
        type: ContainerType.cash,
      ),
      Money.zero,
    ) as Success<MoneyContainer>).value.id;
    final transfers = DriftTransferRepository(db);
    TransferDraft move(String? branch) => TransferDraft(
      from: wallet,
      to: to,
      amount: m(5000),
      date: date,
      fee: m(500),
      feeBranch: branch,
    );
    expect(await transfers.create(move(null)), isA<FailureResult<void>>());
    final result = await transfers.create(move(food)) as Success<String>;
    expect((await repo.watchUsage(id).first).last.progress.progressBp, 9000);
    expect((await book()).slots[food]!.used, m(500));
    await transfers.softDelete(result.value);
    expect((await book()).slots[food]!.used, Money.zero);
    expect(await transfers.restore(result.value), isA<Success<void>>());
    expect(await balance(), 91500);
  });
  test(
    'sum items, link existing purchase, protect due funds, separate copies',
    () async {
      final ledger = DriftEntryRepository(db);
      final e = await ledger.recordPurchase(buy(10000)) as Success<LedgerEntry>;
      final items = [
        for (final n in [35000, 15000, 10000])
          Installment(
            id: '$n',
            name: 'Bill $n',
            amount: m(n),
            anchor: date,
            every: n == 10000 ? 0 : 1,
          ),
      ];
      Future<PlanBranchLimitRecord> first() async =>
          (await repo.limits(id).first).first;
      expect(
        await repo.saveSchedule(await first(), items, false),
        isA<FailureResult<void>>(),
      );
      expect(
        await repo.saveSchedule(await first(), items, true),
        isA<FailureResult<void>>(),
      );
      expect(
        await repo.saveSchedule(await first(), items.take(2).toList(), true),
        isA<FailureResult<void>>(),
      );
      expect(
        await repo.editLimit(id, food, LimitMode.fixed, 70000),
        isA<Success<void>>(),
      );
      expect(
        await repo.saveSchedule(await first(), items, false),
        isA<Success<void>>(),
      );
      expect(
        await ledger.edit(e.value.id, buy(10000, item: '35000')),
        isA<Success<void>>(),
      );
      expect(
        await repo.saveSchedule(await first(), items, true),
        isA<Success<void>>(),
      );
      expect(await balance(), 90000);
      final row = (await book()).slots[food]!;
      expect(row.remaining, m(50000));
      expect(row.outstanding(items.first), m(25000));
      expect(
        await ledger.recordPurchase(buy(25000, item: '35000')),
        isA<Success<void>>(),
      );
      expect(
        await ledger.recordPurchase(buy(1, item: '35000')),
        isA<FailureResult<void>>(),
      );
      expect(
        await repo.saveSchedule(await first(), [], false),
        isA<FailureResult<void>>(),
      );
      final copy = await repo.create(
        DateTime(2027, 1, 12),
        rules: await repo.rulesFor(id),
      ) as Success<String>;
      expect((await repo.limits(copy.value).first).first.limitValue, 50000);
      expect((await first()).limitValue, 60000);
    },
  );
  test('month end clamps without shifting next occurrence and respects noncalendar start', () {
    final i = Installment(
      id: 'a',
      name: 'Bill',
      amount: m(1),
      anchor: DateTime(2024, 1, 31),
      every: 1,
    );
    for (final year in [2024, 2025]) {
      expect(
        i.due(DateTime(year, 2, 12), DateTime(year, 3, 11)),
        DateTime(year, 3, 0),
      );
      expect(
        i.due(DateTime(year, 3, 12), DateTime(year, 4, 11)),
        DateTime(year, 3, 31),
      );
    }
  });
}
