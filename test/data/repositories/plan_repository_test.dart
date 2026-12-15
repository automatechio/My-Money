import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/branch_repository.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/data/repositories/month_end_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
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
  Future<Result<String>> pay(int amount, {String? target}) => repo.addIncome(
    id,
    containerId: wallet,
    amount: Money.piastres(amount),
    label: 'Salary',
    date: date,
    target: target,
  );
  Future<int> amount(String branch) async => (await repo.limits(id).first)
      .firstWhere((l) => l.branchId == branch)
      .computedLimit;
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
    'over-allocation rolls back linked rows and blocks activation',
    () async {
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
    'closing rolls forward 600 EGP once and freezes the original limits',
    () async {
      await db.customStatement(
        "UPDATE branches SET month_end_rule='rollover' WHERE id=?",
        [food],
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
}
