import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/backup_repository.dart';
import 'package:rasid/data/repositories/branch_repository.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/data/repositories/drift_entry_repository.dart';
import 'package:rasid/data/repositories/drift_reconciliation_repository.dart';
import 'package:rasid/data/repositories/month_end_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/installment.dart';
import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';
import 'package:rasid/features/plans/plan_commands.dart';

void main() {
  late AppDatabase db;
  late PlanRepository repo;
  late String id, wallet, food, rent;
  final date = DateTime(2026, 12, 12);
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
    id = (await repo.create(date) as Success<String>).value;
    final branches = await BranchRepository(db).watch().first;
    food = branches.firstWhere((b) => b.name == 'Food').id;
    rent = branches.firstWhere((b) => b.name == 'Rent').id;
  });
  tearDown(() async {
    expect(await db.planLimitIssues(), 0);
    expect((await db.integrityChecks())['balances'], 0);
    await db.close();
  });
  test(
    'salary and extra income share one period without replacing rules',
    () async {
      final jan = DateTime(2027);
      final first = await repo.fund(
        anchor: jan,
        containerId: wallet,
        amount: const Money.piastres(800000),
        label: 'Salary',
        date: date,
        rules: const [
          TemplateRule('Basics', BranchKind.spend, LimitMode.fixed, 200000),
          TemplateRule('Giving', BranchKind.spend, LimitMode.percent, 500),
          TemplateRule('Reserve', BranchKind.save, LimitMode.remainder, null),
        ],
      );
      final plan = (first as Success<String>).value;
      final extra = await repo.fund(
        anchor: jan,
        planId: plan,
        containerId: wallet,
        amount: const Money.piastres(100000),
        label: 'Bonus',
        date: date,
        note: 'December',
      );
      expect(extra, isA<Success<String>>());
      expect((await repo.limits(plan).first).map((l) => l.computedLimit), [
        200000,
        45000,
        655000,
      ]);
      expect((await repo.incomes(plan).first).length, 2);
      expect((await repo.incomes(id).first), isEmpty);
      final entries = await db.select(db.entries).get();
      expect(entries.singleWhere((e) => e.title == 'Bonus').note, 'December');
      expect(entries.fold<int>(0, (s, e) => s + e.amount), 900000);
      expect(
        await repo.fund(
          anchor: DateTime(2027, 2),
          containerId: wallet,
          amount: const Money.piastres(800000),
          label: 'Salary',
          date: date,
          source: entries.first,
        ),
        isA<FailureResult<String>>(),
      );
      expect(await db.select(db.monthlyPlans).get(), hasLength(2));
    },
  );
  test('invalid funded template rolls back draft and deposit', () async {
    final result = await repo.fund(
      anchor: DateTime(2027),
      containerId: wallet,
      amount: const Money.piastres(10000),
      label: 'Pay',
      date: date,
      rules: const [
        TemplateRule('Extra', BranchKind.spend, LimitMode.fixed, -1),
      ],
    );
    expect(result, isA<FailureResult<String>>());
    expect(await db.select(db.monthlyPlans).get(), hasLength(1));
    expect(await db.select(db.planIncomes).get(), isEmpty);
    expect(
      (await db.select(db.entries).get()).where((e) => e.kind == 'income'),
      isEmpty,
    );
  });
  Future<Result<String>> pay(int amount, {String? target}) => repo.addIncome(
    id,
    containerId: wallet,
    amount: Money.piastres(amount),
    label: 'Salary',
    date: date,
    target: target,
  );
  test(
    'open v2 draft upgrades once and admits income below fixed commitments',
    () async {
      await db.customStatement(
        'UPDATE monthly_plans SET rules_version=2 WHERE id=?',
        [id],
      );
      await repo.replaceDraft(id, const [
        TemplateRule('Books', BranchKind.spend, LimitMode.fixed, 265000),
        TemplateRule('Nest', BranchKind.save, LimitMode.remainder, null),
      ]);
      final backup = BackupRepository(db);
      await backup.restore(await backup.export());
      expect((await repo.watchPlans().first).single.rulesVersion, 3);
      expect((await repo.limits(id).first).first.computedLimit, 265000);
      await db.enableGuidance();
      expect(await pay(50000), isA<Success<String>>());
      expect(await repo.activate(id), isA<Success<void>>());
      expect((await repo.limits(id).first).map((r) => r.computedLimit), [
        265000,
        0,
      ]);
      await backup.restore(await backup.export());
      expect(
        await repo.replaceDraft(id, const [
          TemplateRule('Books', BranchKind.spend, LimitMode.fixed, 20000),
          TemplateRule('Gift', BranchKind.spend, LimitMode.percent, 500),
          TemplateRule('Nest', BranchKind.save, LimitMode.remainder, null),
        ]),
        isA<Success<void>>(),
      );
      expect(await pay(50000), isA<Success<String>>());
      expect((await repo.limits(id).first).map((r) => r.computedLimit), [
        20000,
        5000,
        75000,
      ]);
      expect((await repo.watchPlans().first).single.status, 'active');
      expect(
        (await db.select(db.containers).getSingle()).cachedBalance,
        100000,
      );
    },
  );
  test(
    'legacy subscription upgrade is atomic and preserves deposits',
    () async {
      await repo.replaceDraft(id, const [
        TemplateRule('Subscriptions', BranchKind.bills, LimitMode.fixed, 40000),
      ]);
      await pay(100000);
      await repo.activate(id);
      await db.customStatement(
        'UPDATE monthly_plans SET rules_version=1 WHERE id=?',
        [id],
      );
      final row = (await repo.limits(id).first).single;
      final item = Installment(
        id: 'books',
        name: 'Books',
        amount: const Money.piastres(12000),
        anchor: date,
        every: 1,
      );
      expect(
        await repo.saveSchedule(row, [item, item], true),
        isA<FailureResult<void>>(),
      );
      expect((await repo.watchPlans().first).single.rulesVersion, 1);
      expect(await repo.saveSchedule(row, [item], true), isA<Success<void>>());
      final plan = (await repo.watchPlans().first).single;
      expect(plan.rulesVersion, 3);
      expect(plan.totalIncome, 100000);
      expect((await repo.limits(id).first).single.computedLimit, 12000);
      expect(
        (await repo.book(plan)).slots.values.single.items.single.name,
        'Books',
      );
      expect(
        (await db.select(db.containers).getSingle()).cachedBalance,
        100000,
      );
    },
  );
  test('overspending needs no donor, respects wallet, saved total, closing and backup', () async {
    await repo.replaceDraft(id, const [
      TemplateRule('Books', BranchKind.spend, LimitMode.fixed, 40000),
      TemplateRule('Nest', BranchKind.save, LimitMode.remainder, null),
    ]);
    await pay(100000);
    await repo.activate(id);
    final branch = (await repo.limits(id).first).first.branchId;
    final ledger = DriftEntryRepository(db);
    Future<Result<LedgerEntry>> spend(int n, String? target) =>
        ledger.recordPurchase(
          EntryDraft(
            containerId: wallet,
            title: 'Book',
            amount: Money.piastres(n),
            branchId: target,
            occurredAt: date,
          ),
        );
    expect(await spend(50000, branch), isA<Success<LedgerEntry>>());
    expect(await spend(50001, branch), isA<FailureResult<LedgerEntry>>());
    expect(await spend(50000, null), isA<Success<LedgerEntry>>());
    final usage = await repo.watchUsage(id).first;
    expect(usage.first.limit.value, 40000);
    expect(usage.first.used.value, 50000);
    expect(usage.last.slot!.saved, Money.zero);
    expect((await db.select(db.containers).getSingle()).cachedBalance, 0);
    final closing = MonthEndRepository(db);
    final review = await closing.review(id);
    expect(review.saved, Money.zero);
    expect(await closing.settle(review, {}), isA<Success<String>>());
    final snapshot = (await repo.watchPlans().first).single;
    final backup = BackupRepository(db);
    await backup.restore(await backup.export());
    expect((await repo.watchPlans().first).single, snapshot);
    expect(await pay(20000), isA<FailureResult<String>>());
    expect(await spend(1, null), isA<FailureResult<LedgerEntry>>());
  });
  Future<int> amount(String branch) async => (await repo.limits(id).first)
      .firstWhere((l) => l.branchId == branch)
      .computedLimit;
  test(
    '150 purchase and 50 fee explain the 200 gap without duplicate expense',
    () async {
      for (final (kind, amount) in [('purchase', -15000), ('fee', -5000)]) {
        await db
            .into(db.entries)
            .insert(
              EntriesCompanion.insert(
                id: kind,
                containerId: wallet,
                kind: kind,
                amount: amount,
                title: kind,
                occurredAt: date,
                createdAt: date,
                updatedAt: date,
              ),
            );
      }
      final items = await repo.watchUnplanned(id).first;
      expect(items, hasLength(2));
      expect(items.first.wallet, 'Wallet');
      expect(outsideTotal(items).value, 20000);
      expect(
        budgetTotals(
          [],
          const Money.piastres(800000),
          outsideTotal(items),
        ).left.value,
        780000,
      );
      expect(
        outsideTotal([
          ...items,
          (entry: items.first.entry, wallet: 'Other', currency: 'USD'),
        ]).value,
        20000,
      );
      await (db.delete(
        db.entries,
      )..where((e) => e.id.isIn(['purchase', 'fee']))).go();
    },
  );
  test(
    'salary and bonuses preserve targeted and fixed amounts across removal',
    () async {
      await repo.editLimit(id, rent, LimitMode.fixed, 10000);
      expect(await pay(2000000), isA<Success<String>>());
      expect(await repo.activate(id), isA<Success<void>>());
      expect(await amount(food), 500000);
      final bonus = await pay(300000);
      expect(await amount(food), 575000);
      expect(await amount(rent), 10000);
      await pay(300000, target: food);
      expect(await amount(food), 875000);
      await repo.removeIncome((bonus as Success<String>).value);
      expect(await amount(food), 800000);
      expect(
        (await db.select(db.containers).getSingle()).cachedBalance,
        2300000,
      );
    },
  );
  test(
    'legacy v2 over-allocation rolls back linked rows and blocks activation',
    () async {
      await db.customStatement(
        'UPDATE monthly_plans SET rules_version=2 WHERE id=?',
        [id],
      );
      await repo.editLimit(id, rent, LimitMode.fixed, 500000);
      final result = await pay(100000);
      expect(
        (result as FailureResult<String>).failure,
        isA<PlanOverAllocatedFailure>(),
      );
      expect(await db.select(db.planIncomes).get(), isEmpty);
      expect(await db.select(db.entries).get(), hasLength(1));
      expect(await repo.activate(id), isA<FailureResult<void>>());
    },
  );
  test(
    'period uniqueness, only one active and closed limits immutable',
    () async {
      expect(await repo.create(date), isA<FailureResult<String>>());
      await repo.activate(id);
      await repo.settingsUpdate(25, 7);
      final next =
          (await repo.create(DateTime(2027, 1, 28)) as Success<String>).value;
      expect(await repo.activate(next), isA<FailureResult<void>>());
      await db.customStatement(
        "UPDATE monthly_plans SET status='closed' WHERE id=?",
        [id],
      );
      expect(
        await repo.editLimit(id, food, LimitMode.fixed, 999),
        isA<FailureResult<void>>(),
      );
      await BranchRepository(db).save(
        id: food,
        name: 'Food',
        icon: 'food',
        color: '#123456',
        kind: BranchKind.spend,
        mode: LimitMode.fixed,
        value: 400,
      );
      expect(
        (await repo.limits(id).first)
            .firstWhere((l) => l.branchId == food)
            .limitValue,
        2500,
      );
      expect((await repo.watchPlans().first).first.periodStart, '2027-01-25');
    },
  );
  test(
    'legacy closed period keeps transfer-based savings and limits on restore',
    () async {
      await db.customStatement(
        'UPDATE monthly_plans SET rules_version=1 WHERE id=?',
        [id],
      );
      const rules = [
        TemplateRule('Essentials A', BranchKind.spend, LimitMode.fixed, 200000),
        TemplateRule('Giving A', BranchKind.spend, LimitMode.percent, 500),
        TemplateRule(
          'Subscriptions A',
          BranchKind.bills,
          LimitMode.fixed,
          60000,
        ),
        TemplateRule('Reserve A', BranchKind.save, LimitMode.remainder, null),
      ];
      expect(await repo.replaceDraft(id, rules), isA<Success<void>>());
      expect(await pay(800000), isA<Success<String>>());
      expect(await repo.activate(id), isA<Success<void>>());
      final closing = MonthEndRepository(db);
      final next = (await closing.close(
        await closing.review(id),
        {},
      ) as Success<String>).value;
      final exported = await BackupRepository(db).export();
      final restored = AppDatabase(NativeDatabase.memory());
      addTearDown(restored.close);
      await BackupRepository(restored).restore(exported);
      final old = PlanRepository(restored);
      expect(
        (await old.watchPlans().first).singleWhere((p) => p.id == id).status,
        'closed',
      );
      expect((await old.incomes(id).first).single.amount, 800000);
      expect(await old.incomes(next).first, isEmpty);
      final rows = await old.watchUsage(id).first;
      expect(
        {for (final r in rows) r.name: r.limit.value},
        {
          'Essentials A': 200000,
          'Giving A': 40000,
          'Subscriptions A': 60000,
          'Reserve A': 500000,
        },
      );
      expect((await MonthEndRepository(restored).review(id)).saved.value, 0);
      expect(
        (await restored.select(restored.containers).getSingle()).cachedBalance,
        800000,
      );
      expect(await restored.planLimitIssues(), 0);
    },
  );
  test(
    'closing rolls forward 600 EGP once and freezes the original limits',
    () async {
      await db.customStatement(
        "UPDATE plan_branch_limits SET month_end_rule='rollover' WHERE branch_id=? AND plan_id=?",
        [food, id],
      );
      await pay(240000);
      expect(await repo.activate(id), isA<Success<void>>());
      final closing = MonthEndRepository(db);
      final review = await closing.review(id);
      final result = await closing.close(review, {});
      final next = (result as Success<String>).value;
      final row = (await repo.limits(next).first).firstWhere(
        (l) => l.branchId == food,
      );
      expect(row.carriedIn, 60000);
      expect(row.effectiveLimit, row.computedLimit + 60000);
      expect(await closing.close(review, {}), isA<FailureResult<String>>());
      expect(
        await repo.editLimit(id, food, LimitMode.fixed, 1),
        isA<FailureResult<void>>(),
      );
    },
  );
  test(
    'rapid duplicate income is blocked and subsequent commands work',
    () async {
      final commands = PlanCommands(repo, BranchRepository(db));
      Future<Result<String>> submit() => commands.addIncome(
        id,
        containerId: wallet,
        amount: const Money.piastres(50000),
        label: 'Income',
        date: date,
      );
      final first = submit();
      expect(await submit(), isA<FailureResult<String>>());
      expect(await first, isA<Success<String>>());
      expect((await repo.incomes(id).first).length, 1);
      expect(await commands.activate(id), isA<Success<void>>());
    },
  );

  test('empty start, saved rules and reusing a template never edit an earlier month', () async {
    final rules = await repo.rulesFor(id);
    final next =
        (await repo.create(DateTime(2027), rules: []) as Success<String>).value;
    expect(await repo.limits(next).first, isEmpty);
    final changed = [
      const TemplateRule('Family', BranchKind.spend, LimitMode.percent, 4000),
      const TemplateRule(
        'Food',
        BranchKind.spend,
        LimitMode.remainder,
        null,
        icon: 'bank',
        color: '#123456',
      ),
    ];
    expect(await repo.replaceDraft(next, changed), isA<Success<void>>());
    final edited = (await repo.rulesFor(next)).last;
    expect(edited.icon, 'bank');
    expect(edited.color, '#123456');
    expect(
      (await repo.rulesFor(id)).firstWhere((r) => r.name == 'Food').icon,
      rules.firstWhere((r) => r.name == 'Food').icon,
    );
    expect((await repo.rulesFor(next)).map((r) => r.name), ['Family', 'Food']);
    expect(
      (await repo.rulesFor(id)).firstWhere((r) => r.name == 'Food').value,
      2500,
    );
    final third = (await repo.create(
      DateTime(2027, 2),
      rules: rules,
    ) as Success<String>).value;
    expect((await repo.rulesFor(third)).length, rules.length);
    expect(await repo.removeBranch(next, food), isA<Success<void>>());
    expect((await repo.rulesFor(next)).single.name, 'Family');
    expect(
      (await repo.rulesFor(third)).firstWhere((r) => r.name == 'Food').value,
      2500,
    );
  });
  test('conflicting kind rolls back new plan and any new branches', () async {
    final result = await repo.create(
      DateTime(2027),
      rules: const [
        TemplateRule('Created first', BranchKind.spend, LimitMode.fixed, 1000),
        TemplateRule('Food', BranchKind.debt, LimitMode.remainder, null),
      ],
    );
    expect(result, isA<FailureResult<String>>());
    expect(await repo.watchPlans().first, hasLength(1));
    expect(
      (await db.select(db.branches).get()).any(
        (b) => b.name == 'Created first',
      ),
      isFalse,
    );
  });
  test('removal protects targeted income and closed plans', () async {
    await pay(100000, target: food);
    expect(await repo.removeBranch(id, food), isA<FailureResult<void>>());
    await db.customStatement(
      "UPDATE monthly_plans SET status='closed' WHERE id=?",
      [id],
    );
    expect(await repo.removeBranch(id, rent), isA<FailureResult<void>>());
    expect(await repo.replaceDraft(id, []), isA<FailureResult<void>>());
  });

  Future<void> checkBalance(int value, DateTime day) async {
    final result = await DriftReconciliationRepository(
      db,
      clock: FixedAppClock(day),
    ).reconcile(wallet, Money.piastres(value), ReconciliationReason.unknown);
    expect(result, isA<Success<void>>());
  }

  test('reconciled salary links once, survives restore and unlinks without changing money', () async {
    await checkBalance(1000000, date);
    final entry = (await repo.sources(id, wallet).first).single;
    final link = (await repo.linkExisting(id, entry) as Success<String>).value;
    expect(await repo.linkExisting(id, entry), isA<FailureResult<String>>());
    expect((await repo.watchPlans().first).single.totalIncome, 1000000);
    expect(await repo.sources(id, wallet).first, isEmpty);
    expect(await db.select(db.entries).get(), hasLength(2));
    expect(await repo.activate(id), isA<Success<void>>());
    final backup = BackupRepository(db);
    await backup.restore(await backup.export());
    expect((await db.select(db.containers).getSingle()).cachedBalance, 1000000);
    expect(await repo.removeIncome(link), isA<FailureResult<void>>());
    expect(await repo.detachIncome(link), isA<Success<void>>());
    expect((await db.select(db.containers).getSingle()).cachedBalance, 1000000);
    expect(
      (await db.select(db.reconciliations).getSingle()).difference,
      1000000,
    );
    expect((await repo.watchPlans().first).single.totalIncome, 0);
    expect((await repo.sources(id, wallet).first).single.id, entry.id);
  });
  test('source filter excludes negatives, sources older than the preceding period and closed plan writes', () async {
    await checkBalance(50000, DateTime(2026, 10, 31));
    await checkBalance(30000, date);
    expect(await repo.sources(id, wallet).first, isEmpty);
    await checkBalance(40000, date);
    final row = (await repo.sources(id, wallet).first).single;
    await repo.editLimit(id, rent, LimitMode.fixed, 50000);
    final link = await repo.linkExisting(id, row);
    expect(link, isA<Success<String>>());
    expect((await repo.incomes(id).first).single.amount, 10000);
    expect((await db.select(db.containers).getSingle()).cachedBalance, 40000);
    expect(await repo.linkExisting(id, row), isA<FailureResult<String>>());
    expect(
      await repo.detachIncome((link as Success<String>).value),
      isA<Success<void>>(),
    );
    expect((await repo.sources(id, wallet).first).single.id, row.id);
    await db.customStatement(
      "UPDATE monthly_plans SET status='closed' WHERE id=?",
      [id],
    );
    expect(await repo.linkExisting(id, row), isA<FailureResult<String>>());
  });

  test('month close keeps only selected branches and adding a second remainder rolls back', () async {
    const rest = TemplateRule(
      'Daily',
      BranchKind.spend,
      LimitMode.remainder,
      null,
    );
    expect(await repo.replaceDraft(id, [rest]), isA<Success<void>>());
    expect(
      await repo.addRule(
        id,
        const TemplateRule(
          'Spare',
          BranchKind.spend,
          LimitMode.remainder,
          null,
        ),
      ),
      isA<FailureResult<void>>(),
    );
    expect(
      (await db.select(db.branches).get()).any((b) => b.name == 'Spare'),
      isFalse,
    );
    await pay(20000);
    await repo.activate(id);
    final closing = MonthEndRepository(db);
    final next = await closing.close(await closing.review(id), {});
    expect(
      (await repo.rulesFor((next as Success<String>).value)).single.name,
      'Daily',
    );
    expect((await repo.incomes(next.value).first), isEmpty);
  });
}
