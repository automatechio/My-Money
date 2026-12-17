// ignore_for_file: deprecated_member_use
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/backup_repository.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/data/repositories/drift_entry_repository.dart';
import 'package:rasid/data/repositories/drift_reconciliation_repository.dart';
import 'package:rasid/data/repositories/month_end_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/carry.dart';
import 'package:rasid/domain/engine/distribution_engine.dart';
import 'package:rasid/domain/engine/installment.dart';
import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';
import 'package:rasid/features/reconciliation/month_end_screen.dart';

void main() {
  late AppDatabase db;
  late PlanRepository repo;
  late String id, wallet, service, giving;
  final date = DateTime(2026, 12, 12);
  Future<Result<String>> pay(int amount, {String? target}) => repo.addIncome(
    id,
    containerId: wallet,
    amount: Money.piastres(amount),
    label: 'Salary',
    date: date,
    target: target,
  );

  late MonthEndRepository closing;
  final jan = DateTime(2027, 1, 5);
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory(), clock: FixedAppClock(jan));
    closing = MonthEndRepository(db);
    repo = PlanRepository(db);
    for (var i = 0; i < 7; i++) {
      wallet = (await DriftContainerRepository(db).create(
        ContainerDetails(
          name: 'Wallet $i',
          icon: 'wallet',
          color: '#123456',
          type: ContainerType.cash,
        ),
        Money.zero,
      ) as Success<MoneyContainer>).value.id;
    }
    id = (await repo.create(
      date,
      rules: const [
        TemplateRule('Daily', BranchKind.spend, LimitMode.fixed, 200000),
        TemplateRule('Giving', BranchKind.spend, LimitMode.percent, 500),
        TemplateRule('Services', BranchKind.bills, LimitMode.fixed, 60000),
        TemplateRule('Nest', BranchKind.save, LimitMode.remainder, null),
      ],
    ) as Success<String>).value;
    final rows = await repo.limits(id).first;
    service = rows[2].branchId;
    giving = rows[1].branchId;
    expect(await pay(800000), isA<Success<String>>());
    expect(await repo.activate(id), isA<Success<void>>());
    expect(
      await DriftEntryRepository(db).recordPurchase(
        EntryDraft(
          containerId: wallet,
          amount: const Money.piastres(25000),
          title: 'Gift',
          occurredAt: date,
          branchId: giving,
        ),
      ),
      isA<Success<void>>(),
    );
  });
  tearDown(() async {
    expect(await db.planLimitIssues(), 0);
    expect((await db.integrityChecks())['balances'], 0);
    await db.close();
  });
  Money m(int n) => Money.piastres(n);

  Future<String> draft() async {
    final key = (await repo.create(
      jan,
      rules: await repo.rulesFor(id),
    ) as Success<String>).value;
    expect(
      await repo.addIncome(
        key,
        containerId: wallet,
        amount: m(1000000),
        date: jan,
        label: 'New salary',
      ),
      isA<Success<void>>(),
    );
    return key;
  }

  for (final (mode, target, rest) in [
    (CarryMode.archive, 50000, 690000),
    (CarryMode.funded, 65000, 690000),
    (CarryMode.obligation, 65000, 675000),
    (CarryMode.fraction, 57500, 682500),
    (CarryMode.proportional, 68750, 671250),
  ]) {
    test(
      'seven wallets: ${mode.name} conserves funds, freezes report and restores',
      () async {
        final next = await draft();
        final wallets = await db.select(db.containers).get();
        final entries = await db.select(db.entries).get();
        final r = await closing.review(id);
        final choices = {giving: (mode: mode, bp: 5000, target: giving)};
        final preview =
            (r.forecast(choices) as Success<DistributionResult>).value;
        expect(preview.limits[r.targets.last.branchId]!.value, rest);
        expect(await closing.settle(r, choices), isA<Success<String>>());
        expect(await closing.settle(r, choices), isA<FailureResult<void>>());
        expect(await db.select(db.containers).get(), wallets);
        expect(await db.select(db.entries).get(), entries);
        final limits = await repo.limits(next).first;
        expect(limits[1].effectiveLimit, target);
        expect(limits.last.effectiveLimit, rest);
        expect(await repo.activate(next), isA<Success<void>>());
        final archived = (await closing.review(id)).data;
        final backup = BackupRepository(db);
        await backup.restore(await backup.export());
        expect((await closing.review(id)).data, archived);
      },
    );
  }
  test(
    'archive needs no draft or move even for an old transfer rule',
    () async {
      await db.customStatement(
        "UPDATE plan_branch_limits SET month_end_rule='move_to_savings',linked_container_id=? WHERE branch_id=?",
        [wallet, giving],
      );
      final entries = await db.select(db.entries).get();
      expect(
        await closing.settle(await closing.review(id), {}),
        isA<Success<String>>(),
      );
      expect(await db.select(db.monthlyPlans).get(), hasLength(1));
      expect(await db.select(db.entries).get(), entries);
    },
  );
  test('pending partial bill is allocated once inside the carry', () async {
    final row = (await repo.limits(id).first)[2];
    expect(
      await repo.saveSchedule(row, [
        Installment(
          id: 'phone',
          name: 'Phone',
          amount: m(35000),
          anchor: date,
          every: 1,
        ),
      ], false),
      isA<Success<void>>(),
    );
    await DriftEntryRepository(db).recordPurchase(
      EntryDraft(
        containerId: wallet,
        amount: m(10000),
        title: 'Payment',
        occurredAt: date,
        branchId: service,
        installment: 'phone',
      ),
    );
    expect(
      await closing.settle(await closing.review(id), {
        service: (mode: CarryMode.funded, bp: 10000, target: service),
      }),
      isA<Success<void>>(),
    );
    final next = await draft();
    final p = (await repo.watchPlans().first).firstWhere((p) => p.id == next);
    final carry = (await repo.pendingCarry(p)).single;
    expect(await repo.activate(next), isA<FailureResult<void>>());
    expect(await repo.applyPending(next, carry, service), isA<Success<void>>());
    expect(
      await repo.applyPending(next, carry, service),
      isA<FailureResult<void>>(),
    );
    final slot = (await repo.book(p)).slots[service]!;
    expect(slot.limit, m(110000));
    expect(slot.items.first.amount, m(25000));
    expect(slot.free, m(50000));
  });
  test(
    'stale preview and mid-close failure cannot change next draft',
    () async {
      final before = await closing.review(id);
      final next = await draft();
      final choices = {
        giving: (mode: CarryMode.funded, bp: 10000, target: giving),
      };
      expect(await closing.settle(before, choices), isA<FailureResult<void>>());
      await db.customStatement(
        "CREATE TRIGGER fail_close BEFORE UPDATE OF closing_report ON monthly_plans BEGIN SELECT RAISE(ABORT,'interrupt'); END",
      );
      expect(
        await closing.settle(await closing.review(id), choices),
        isA<FailureResult<void>>(),
      );
      expect((await repo.limits(next).first)[1].carrySpec, isNull);
      expect((await closing.review(id)).closed, isFalse);
    },
  );

  testWidgets(
    'cancel archive preview without asking for a transfer or changing balances',
    (tester) async {
      final preview = await tester.runAsync(() => closing.review(id));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            monthReviewProvider(id).overrideWith((ref) async => preview!),
          ],
          child: MaterialApp(
            theme: AppTheme.navyLight,
            home: MonthEndScreen(planId: id),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Wallet balances stay unchanged.'),
        findsOneWidget,
      );
      final button = find.text('Close and save report');
      await tester.scrollUntilVisible(button, 160);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(
        (await tester.runAsync(() => closing.review(id)))!.closed,
        isFalse,
      );
    },
  );
  test(
    'early income cannot fund cash carry and closed report stays unchanged',
    () async {
      final date = DateTime(2026, 12, 29);
      expect(
        await DriftReconciliationRepository(
          db,
          clock: FixedAppClock(date),
        ).reconcile(wallet, m(5000), ReconciliationReason.unknown),
        isA<Success<void>>(),
      );
      final next = (await repo.create(
        jan,
        rules: await repo.rulesFor(id),
      ) as Success<String>).value;
      expect(
        await repo.addIncome(
          next,
          containerId: wallet,
          amount: m(1000000),
          date: DateTime(2026, 12, 30),
          label: 'Early salary',
        ),
        isA<Success<void>>(),
      );
      final review = await closing.review(id);
      expect(review.funds, m(5000));
      expect(
        await closing.settle(review, {
          giving: (mode: CarryMode.funded, bp: 10000, target: giving),
        }),
        isA<FailureResult<void>>(),
      );
      expect((await closing.review(id)).closed, isFalse);
      expect(await closing.settle(review, {}), isA<Success<void>>());
      expect(await repo.activate(next), isA<Success<void>>());
      expect((await closing.review(id)).income, m(800000));
    },
  );
}
