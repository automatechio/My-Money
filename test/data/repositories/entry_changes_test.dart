import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/activity_repository.dart';
import 'package:rasid/data/repositories/backup_repository.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/data/repositories/drift_entry_repository.dart';
import 'package:rasid/data/repositories/drift_reconciliation_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';

void main() {
  late AppDatabase db;
  late PlanRepository repo;
  late String id, wallet, food;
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

    id = (await repo.create(
      date,

      rules: const [
        TemplateRule('Daily', BranchKind.spend, LimitMode.fixed, 40000),
        TemplateRule('Home', BranchKind.spend, LimitMode.fixed, 30000),
        TemplateRule('Nest', BranchKind.save, LimitMode.remainder, null),
      ],
    ) as Success<String>).value;
    final rows = await repo.limits(id).first;
    food = rows.first.branchId;

    expect(await pay(100000), isA<Success<String>>());
    expect(await repo.activate(id), isA<Success<void>>());
  });
  tearDown(() async {
    expect(await db.planLimitIssues(), 0);
    expect((await db.integrityChecks())['balances'], 0);
    await db.close();
  });
  Future<List<ActivityItem>> log({bool unclassified = false}) =>
      ActivityRepository(db).watch(recent, unclassified: unclassified).first;
  Future<int> balance() async =>
      (await db.select(db.containers).getSingle()).cachedBalance;
  Money m(int n) => Money.piastres(n);
  EntryDraft draft(int n, {String? branch}) => EntryDraft(
    containerId: wallet,
    occurredAt: date,
    title: 'Books',
    amount: m(n),
    branchId: branch,
  );
  Future<LedgerEntry> income() async =>
      (await log()).firstWhere((i) => i.entry.kind == EntryKind.income).entry;
  DriftReconciliationRepository checks() =>
      DriftReconciliationRepository(db, clock: FixedAppClock(date));
  test('balance only, opt in and back without double debit', () async {
    expect(
      await checks().reconcile(wallet, m(99001), ReconciliationReason.unknown),
      isA<Success<void>>(),
    );
    final item = (await log()).firstWhere(
      (i) => i.entry.kind == EntryKind.adjustment,
    );
    expect(await log(unclassified: true), isEmpty);
    expect(
      await repo.classifyDifference(item.entry, draft(999, branch: food)),
      isA<Success<void>>(),
    );
    final updated = (await log()).singleWhere(
      (i) => i.entry.id == item.entry.id,
    );
    expect(updated.entry.branchId, food);
    expect(
      (await repo.book((await repo.watchPlans().first).single))
          .slots[food]!
          .remaining
          .value,
      39001,
    );
    expect(
      await repo.classifyDifference(updated.entry, null),
      isA<Success<void>>(),
    );
    expect(await balance(), 99001);
    expect(
      (await checks().history(wallet).first).single.difference.value,
      -999,
    );
    expect(
      (await repo.book((await repo.watchPlans().first).single))
          .slots[food]!
          .remaining
          .value,
      40000,
    );
  });
  test(
    'positive adjustment links once and invalid or stale checks roll back',
    () async {
      expect(
        await checks().reconcile(
          wallet,
          m(100300),
          ReconciliationReason.unknown,
          incomePlan: 'missing',
        ),
        isA<FailureResult<void>>(),
      );
      expect(
        await checks().reconcile(
          wallet,
          m(100300),
          ReconciliationReason.unknown,
          expectedBalance: m(1),
        ),
        isA<FailureResult<void>>(),
      );
      expect(await balance(), 100000);
      expect(await checks().history(wallet).first, isEmpty);
      expect(
        await checks().reconcile(
          wallet,
          m(100300),
          ReconciliationReason.unknown,
          incomePlan: id,
        ),
        isA<Success<void>>(),
      );
      final item = (await log()).singleWhere(
        (i) => i.entry.kind == EntryKind.adjustment,
      );
      expect(item.planId, id);
      expect((await repo.watchPlans().first).single.totalIncome, 100300);
      expect(
        await repo.chooseIncomePeriod(item.entry, null),
        isA<Success<void>>(),
      );
      expect(await balance(), 100300);
      expect((await repo.watchPlans().first).single.totalIncome, 100000);
    },
  );
  test(
    'stale bulk change rolls back every classification, closed period locked',
    () async {
      final ledger = DriftEntryRepository(db);
      await ledger.recordPurchase(draft(30));
      await ledger.recordPurchase(draft(45));
      final rows = await log(unclassified: true);
      expect(rows, hasLength(2));
      expect(
        await repo.describeEntry(rows.last.entry, 'Renamed', 'Test'),
        isA<Success<void>>(),
      );
      expect(
        await repo.assignExpenses(rows.map((r) => r.entry).toList(), food),
        isA<FailureResult<void>>(),
      );
      final fresh = await log(unclassified: true);
      expect(fresh, hasLength(2));
      expect(
        await repo.assignExpenses(fresh.map((r) => r.entry).toList(), food),
        isA<Success<void>>(),
      );
      expect(await log(unclassified: true), isEmpty);
      expect(await balance(), 99925);
      final current = (await log()).firstWhere((r) => r.entry.branchId == food);
      await db.customStatement(
        "UPDATE monthly_plans SET status='closed' WHERE id=?",
        [id],
      );
      expect(
        await repo.describeEntry(current.entry, 'Changed', null),
        isA<FailureResult<void>>(),
      );
      expect(
        await repo.reviseIncome(await income(), draft: draft(200000)),
        isA<FailureResult<void>>(),
      );
      expect(await balance(), 99925);
    },
  );
  test('reconciled expense with independent reason and old links survives export and restore', () async {
    expect(
      await checks().reconcile(
        wallet,
        m(95000),
        ReconciliationReason.fee,
        purchase: draft(5000),
      ),
      isA<Success<void>>(),
    );
    final fee = (await log(unclassified: true)).single.entry;
    expect(await repo.assignExpenses([fee], food), isA<Success<void>>());
    final backup = BackupRepository(db);
    await backup.restore(await backup.export());
    final row = (await log()).singleWhere((r) => r.entry.id == fee.id);
    expect(row.entry.branchId, food);
    expect(row.entry.reconciliationId, fee.reconciliationId);
    expect(
      (await checks().history(wallet).first).single.reason,
      ReconciliationReason.fee,
    );
    expect(await balance(), 95000);
    expect((await repo.watchPlans().first).single.totalIncome, 100000);
    expect(
      (await repo.book((await repo.watchPlans().first).single))
          .slots[food]!
          .remaining
          .value,
      35000,
    );
  });
  test('linked salary changes, insufficient funds rolls back, moving keeps one deposit', () async {
    final original = await income();
    expect(
      await repo.reviseIncome(original, draft: draft(120000)),
      isA<Success<void>>(),
    );
    expect(await balance(), 120000);
    expect((await repo.watchPlans().first).single.totalIncome, 120000);
    await DriftEntryRepository(db).recordPurchase(draft(3000));
    expect(
      await repo.reviseIncome(await income(), draft: draft(1)),
      isA<FailureResult<void>>(),
    );
    expect(await balance(), 117000);
    final next = (await repo.create(
      DateTime(2027),
      rules: const [
        TemplateRule('Food', BranchKind.spend, LimitMode.remainder, null),
      ],
    ) as Success<String>).value;
    expect(
      await repo.chooseIncomePeriod(await income(), next),
      isA<Success<void>>(),
    );
    final plans = await repo.watchPlans().first;
    expect(plans.firstWhere((p) => p.id == id).totalIncome, 0);
    expect(plans.firstWhere((p) => p.id == next).totalIncome, 120000);
    expect((await income()).id, original.id);
    expect(await balance(), 117000);
  });
}
