import 'package:drift/drift.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/database/daos/containers_dao.dart';
import 'package:rasid/data/repositories/balance_cache.dart';
import 'package:rasid/data/repositories/branch_repository.dart';
import 'package:rasid/domain/engine/branch_progress.dart';
import 'package:rasid/domain/engine/distribution_engine.dart';
import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';

part 'plan_customization.dart';
part 'plan_usage.dart';
part 'existing_income.dart';

String planDate(DateTime d) => d.toIso8601String().substring(0, 10);

class PlanRepository extends PlanStore with PlanUsageQueries {
  const PlanRepository(super.db);
  Stream<List<MonthlyPlanRecord>> watchPlans() => (db.select(
    db.monthlyPlans,
  )..orderBy([(p) => OrderingTerm.desc(p.periodStart)])).watch();
  Stream<SettingsRecord> settings() => db.select(db.settings).watchSingle();
  Stream<List<PlanBranchLimitRecord>> limits(String plan) =>
      (db.select(db.planBranchLimits)
            ..where((l) => l.planId.equals(plan))
            ..orderBy([(l) => OrderingTerm.asc(l.sortOrder)]))
          .watch();
  Stream<List<PlanIncomeRecord>> incomes(String plan) =>
      (db.select(db.planIncomes)..where((i) => i.planId.equals(plan))).watch();
  Future<Result<void>> settingsUpdate(int day, int reminder) => write(() async {
    require(day >= 1 && day <= 28 && reminder >= 0 && reminder <= 365);
    await (db.update(db.settings)..where((s) => s.id.equals(1))).write(
      SettingsCompanion(
        monthStartDay: Value(day),
        rebalanceReminderDays: Value(reminder),
        updatedAt: Value(now),
      ),
    );
  });
  Future<MonthlyPlanRecord> _editable(String id) async {
    final row = await (db.select(
      db.monthlyPlans,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if (row == null) throw const PlanAbort(NotFoundFailure());
    require(row.status != 'closed', const ConflictFailure());
    return row;
  }

  Future<Result<String>> create(DateTime date, {List<TemplateRule>? rules}) =>
      write(() async {
        final settings = await db.select(db.settings).getSingle();
        final period = PlanPeriodCalculator.calculate(
          date,
          settings.monthStartDay,
        );
        final start = planDate(period.start), end = planDate(period.end);
        final overlaps =
            await (db.select(db.monthlyPlans)..where(
                  (p) =>
                      p.periodEnd.isBiggerOrEqualValue(start) &
                      p.periodStart.isSmallerOrEqualValue(end),
                ))
                .get();
        require(overlaps.isEmpty, const ConflictFailure());
        final id = db.ids.next();
        await db
            .into(db.monthlyPlans)
            .insert(
              MonthlyPlansCompanion.insert(
                id: id,
                periodStart: start,
                periodEnd: end,
                createdAt: now,
                updatedAt: now,
              ),
            );
        if (rules != null) {
          await _applyRules(id, rules);
          return id;
        }
        final branches = await (db.select(
          db.branches,
        )..where((b) => b.isArchived.equals(0))).get();
        for (final branch in branches) {
          await _snapshot(id, branch);
        }
        await _calculate(id, allowDraftOverage: true);
        return id;
      });
  Future<void> _snapshot(String plan, BranchRecord b) => db
      .into(db.planBranchLimits)
      .insert(
        PlanBranchLimitsCompanion.insert(
          id: db.ids.next(),
          planId: plan,
          branchId: b.id,
          sortOrder: Value(b.sortOrder),
          limitMode: b.limitMode,
          limitValue: Value(b.limitValue),
          createdAt: now,
          updatedAt: now,
        ),
      );
  Future<Result<void>> addBranch(String id, String branch) => write(() async {
    final plan = await _editable(id);
    final row =
        await (db.select(db.branches)
              ..where((b) => b.id.equals(branch) & b.isArchived.equals(0)))
            .getSingleOrNull();
    if (row == null) throw const PlanAbort(NotFoundFailure());
    await _snapshot(id, row);
    await _calculate(id, allowDraftOverage: plan.status == 'draft');
  });
  Future<Result<void>> editLimit(
    String id,
    String branch,
    LimitMode mode,
    int? value,
  ) => write(() async {
    final plan = await _editable(id);
    final changed =
        await (db.update(
          db.planBranchLimits,
        )..where((l) => l.planId.equals(id) & l.branchId.equals(branch))).write(
          PlanBranchLimitsCompanion(
            limitMode: Value(mode.sqlValue),
            limitValue: Value(value),
            updatedAt: Value(now),
          ),
        );
    require(changed == 1, const NotFoundFailure());
    await _calculate(id, allowDraftOverage: plan.status == 'draft');
  });
  Future<Result<void>> activate(String id) => write(() async {
    await _editable(id);
    final other = await (db.select(
      db.monthlyPlans,
    )..where((p) => p.status.equals('active') & p.id.equals(id).not())).get();
    require(other.isEmpty, const ConflictFailure());
    await _calculate(id);
    await (db.update(db.monthlyPlans)..where((p) => p.id.equals(id))).write(
      MonthlyPlansCompanion(
        status: const Value('active'),
        updatedAt: Value(now),
      ),
    );
  });
  Future<Result<String>> addIncome(
    String id, {
    required String containerId,
    required Money amount,
    required String label,
    required DateTime date,
    String? target,
  }) => write(() async {
    final plan = await _editable(id);
    final local = planDate(date.toLocal());
    require(
      amount.value > 0 &&
          label.trim().isNotEmpty &&
          label.trim().length <= 100 &&
          local.compareTo(plan.periodStart) >= 0 &&
          local.compareTo(plan.periodEnd) <= 0,
    );
    final dao = ContainersDao(db);
    final wallet = await dao.find(containerId);
    require(
      wallet != null && wallet.isArchived == 0 && wallet.currency == 'EGP',
      const ArchivedContainerFailure(),
    );
    final link = db.ids.next(), entry = db.ids.next();
    await db.customStatement('PRAGMA defer_foreign_keys = ON');
    await db
        .into(db.entries)
        .insert(
          EntriesCompanion.insert(
            id: entry,
            containerId: containerId,
            kind: 'income',
            amount: amount.value,
            title: label.trim(),
            planIncomeId: Value(link),
            occurredAt: date.toUtc(),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.planIncomes)
        .insert(
          PlanIncomesCompanion.insert(
            id: link,
            planId: id,
            entryId: entry,
            amount: amount.value,
            distribution: Value(target == null ? 'by_plan' : 'single_branch'),
            targetBranchId: Value(target),
            createdAt: now,
          ),
        );
    await _calculate(id);
    await BalanceCache(dao).recompute(containerId, now);
    return link;
  });
  Future<Result<void>> removeIncome(String link) => write(() async {
    final income = await (db.select(
      db.planIncomes,
    )..where((i) => i.id.equals(link))).getSingleOrNull();
    if (income == null) throw const PlanAbort(NotFoundFailure());
    await _editable(income.planId);
    final entry =
        await (db.select(db.entries)..where(
              (e) =>
                  e.id.equals(income.entryId) &
                  e.planIncomeId.equals(link) &
                  e.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    if (entry == null) throw const PlanAbort(LedgerIntegrityFailure());
    require(entry.kind == 'income' && entry.reconciliationId == null);
    final dao = ContainersDao(db);
    final wallet = await dao.find(entry.containerId);
    require(
      wallet != null && wallet.isArchived == 0,
      const ArchivedContainerFailure(),
    );
    require(
      wallet!.allowNegative != 0 ||
          await dao.balance(wallet.id) >= entry.amount,
      InsufficientFundsFailure(
        containerName: wallet.name,
        available: Money.piastres(wallet.cachedBalance),
        requiredAmount: Money.piastres(entry.amount),
      ),
    );
    await dao.updateEntry(
      entry.id,
      EntriesCompanion(
        deletedAt: Value(now),
        planIncomeId: const Value(null),
        updatedAt: Value(now),
      ),
    );
    await (db.delete(db.planIncomes)..where((i) => i.id.equals(link))).go();
    await _calculate(income.planId);
    await BalanceCache(dao).recompute(wallet.id, now);
  });
  Future<void> _calculate(String id, {bool allowDraftOverage = false}) async {
    final limits = await (db.select(
      db.planBranchLimits,
    )..where((l) => l.planId.equals(id))).get();
    final incomes = await (db.select(
      db.planIncomes,
    )..where((i) => i.planId.equals(id))).get();
    final result = previewPlan(limits, incomes);
    if (result is FailureResult<DistributionResult>) {
      if (allowDraftOverage && result.failure is PlanOverAllocatedFailure) {
        // Incomplete drafts still reflect their actual income. Never leave
        // yesterday's computed limits visible after an income was detached.
        final total = incomes.fold(
          Money.zero,
          (sum, i) => sum + Money.piastres(i.amount),
        );
        await (db.update(db.monthlyPlans)..where((p) => p.id.equals(id))).write(
          MonthlyPlansCompanion(
            totalIncome: Value(total.value),
            updatedAt: Value(now),
          ),
        );
        for (final row in limits) {
          await (db.update(
            db.planBranchLimits,
          )..where((l) => l.id.equals(row.id))).write(
            PlanBranchLimitsCompanion(
              computedLimit: const Value(0),
              effectiveLimit: Value(row.carriedIn),
              updatedAt: Value(now),
            ),
          );
        }
        return;
      }
      throw PlanAbort(result.failure);
    }
    final distribution = (result as Success<DistributionResult>).value;
    final total = distribution.assigned + distribution.unassigned;
    await (db.update(db.monthlyPlans)..where((p) => p.id.equals(id))).write(
      MonthlyPlansCompanion(
        totalIncome: Value(total.value),
        updatedAt: Value(now),
      ),
    );
    for (final l in limits) {
      final computed = distribution.limits[l.branchId]!;
      final effective = computed + Money.piastres(l.carriedIn);
      await (db.update(
        db.planBranchLimits,
      )..where((row) => row.id.equals(l.id))).write(
        PlanBranchLimitsCompanion(
          computedLimit: Value(computed.value),
          effectiveLimit: Value(effective.value),
          updatedAt: Value(now),
        ),
      );
    }
  }
}

Result<DistributionResult> previewPlan(
  List<PlanBranchLimitRecord> limits,
  List<PlanIncomeRecord> incomes,
) {
  var byPlan = Money.zero;
  final direct = <String, Money>{};
  for (final income in incomes) {
    final value = Money.piastres(income.amount);
    final target = income.targetBranchId;
    if (target == null) {
      byPlan = byPlan + value;
    } else {
      direct[target] = (direct[target] ?? Money.zero) + value;
    }
  }
  return distributeIncome(
    income: byPlan,
    directIncome: direct,
    rules: [
      for (final limit in limits)
        DistributionRule(
          branchId: limit.branchId,
          mode: LimitMode.values.firstWhere(
            (m) => m.sqlValue == limit.limitMode,
          ),
          value: limit.limitValue,
        ),
    ],
  );
}
