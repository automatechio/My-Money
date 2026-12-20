import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/database/daos/containers_dao.dart';
import 'package:rasid/data/repositories/balance_cache.dart';
import 'package:rasid/data/repositories/branch_repository.dart';
import 'package:rasid/domain/engine/branch_progress.dart';
import 'package:rasid/domain/engine/carry.dart';
import 'package:rasid/domain/engine/distribution_engine.dart';
import 'package:rasid/domain/engine/installment.dart';
import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';

part 'entry_changes.dart';
part 'budget_book.dart';
part 'carry_forward.dart';
part 'plan_customization.dart';
part 'plan_usage.dart';
part 'existing_income.dart';

DateTime previousStart(MonthlyPlanRecord plan) {
  final d = DateTime.parse(plan.periodStart);
  return DateTime(d.year, d.month - 1, d.day);
}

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

  Future<Result<String>> create(
    DateTime date, {
    List<TemplateRule>? rules,
    bool advisory = true,
  }) => write(() async {
    final settings = await db.select(db.settings).getSingle();
    final period = PlanPeriodCalculator.calculate(date, settings.monthStartDay);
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
            rulesVersion: Value(advisory ? 3 : 2),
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
          name: Value(b.name),
          color: Value(b.color),
          icon: Value(b.icon),
          kind: Value(b.kind),
          monthEndRule: Value(b.monthEndRule),
          alertAtBp: Value(b.alertAtBp),
          linkedContainerId: Value(b.linkedContainerId),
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
        await (db.update(db.planBranchLimits)..where(
              (l) =>
                  l.planId.equals(id) &
                  l.branchId.equals(branch) &
                  l.sumItems.equals(0),
            ))
            .write(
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
    final candidate = await _editable(id);
    final other = await (db.select(
      db.monthlyPlans,
    )..where((p) => p.status.equals('active') & p.id.equals(id).not())).get();
    require(other.isEmpty, const ConflictFailure());
    require((await pendingCarry(candidate)).isEmpty, const ConflictFailure());
    if (candidate.status == 'draft') await _checkEarlyFunding(candidate);
    await _calculate(id);
    await (db.update(db.monthlyPlans)..where((p) => p.id.equals(id))).write(
      MonthlyPlansCompanion(
        status: const Value('active'),
        updatedAt: Value(now),
      ),
    );
  });
  // Money posted ahead of its plan must still be present at the boundary.
  // Later purchases belong to the target period and are counted by usage.
  Future<void> _checkEarlyFunding(MonthlyPlanRecord plan) async {
    final start = DateTime.parse(plan.periodStart);
    final cutoff = start.millisecondsSinceEpoch;
    final early = await db
        .customSelect(
          '''
      SELECT COALESCE(SUM(i.amount),0) AS n FROM plan_incomes i
      JOIN entries e ON e.id=i.entry_id WHERE i.plan_id=? AND e.occurred_at<?
    ''',
          variables: [Variable.withString(plan.id), Variable.withInt(cutoff)],
        )
        .map((r) => r.read<int>('n'))
        .getSingle();
    if (early != 0) {
      require(!db.clock.nowLocal().isBefore(start), const ConflictFailure());
    }
    if (plan.rulesVersion == 3) return;
    final opening = await db
        .customSelect(
          """
      SELECT COALESCE(SUM(e.amount),0) AS n FROM entries e
      JOIN containers c ON c.id=e.container_id WHERE c.currency='EGP'
      AND c.is_archived=0 AND e.deleted_at IS NULL AND e.occurred_at<?
    """,
          variables: [Variable.withInt(cutoff)],
        )
        .map((r) => r.read<int>('n'))
        .getSingle();
    final carried = await (db.select(
      db.planBranchLimits,
    )..where((l) => l.planId.equals(plan.id))).get();
    final needed = carried.fold(
      Money.piastres(early),
      (n, l) => l.carriedIn > 0 ? n + Money.piastres(l.carriedIn) : n,
    );
    if (needed.isZero) return;
    final available = Money.piastres(opening);
    if (available.compareTo(needed) < 0) {
      throw PlanAbort(EarlyFundingFailure(needed - available));
    }
  }

  /// A new period and its first deposit must either both exist or both roll back.
  /// Existing periods only accept additional funds, never replacement rules.
  Future<Result<String>> fund({
    required DateTime anchor,
    required String containerId,
    required Money amount,
    required String label,
    required DateTime date,
    String? planId,
    List<TemplateRule>? rules,
    EntryRecord? source,
    String? note,
    String? requestId,
  }) => write(() async {
    String unwrap(Result<String> r) {
      if (r is FailureResult<String>) throw PlanAbort(r.failure);
      return (r as Success<String>).value;
    }

    require(planId == null || rules == null);
    final id = planId ?? unwrap(await create(anchor, rules: rules ?? const []));
    final plan = await _editable(id);
    require(plan.periodStart == planDate(anchor), const ConflictFailure());
    if (source != null) {
      require(
        source.containerId == containerId && source.amount == amount.value,
      );
      unwrap(await linkExisting(id, source));
    } else {
      unwrap(
        await addIncome(
          id,
          containerId: containerId,
          amount: amount,
          label: label,
          date: date,
          note: note,
          requestId: requestId,
        ),
      );
    }
    return id;
  });

  Future<Result<String>> addIncome(
    String id, {
    required String containerId,
    required Money amount,
    required String label,
    required DateTime date,
    String? target,
    String? note,
    String? requestId,
  }) => write(() async {
    final plan = await _editable(id);
    final local = planDate(date.toLocal());
    require(
      amount.value > 0 &&
          label.trim().isNotEmpty &&
          label.trim().length <= 100 &&
          (note?.length ?? 0) <= 500 &&
          local.compareTo(planDate(previousStart(plan))) >= 0 &&
          local.compareTo(plan.periodEnd) <= 0,
    );
    final dao = ContainersDao(db);
    final wallet = await dao.find(containerId);
    require(
      wallet != null && wallet.isArchived == 0 && wallet.currency == 'EGP',
      const ArchivedContainerFailure(),
    );
    final link = db.ids.next(), entry = requestId ?? db.ids.next();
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
            note: Value(note),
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
    if (plan.status == 'active') await _checkEarlyFunding(plan);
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
  Future<void> recalculateCarry(String id, {required bool draft}) =>
      _calculate(id, allowDraftOverage: draft);
  Future<void> _calculate(String id, {bool allowDraftOverage = false}) async {
    final limits = await (db.select(
      db.planBranchLimits,
    )..where((l) => l.planId.equals(id))).get();
    final incomes = await (db.select(
      db.planIncomes,
    )..where((i) => i.planId.equals(id))).get();
    final current = await _editable(id);
    final result = previewPlan(
      limits,
      incomes,
      advisory: current.rulesVersion == 3,
    );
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
    final plan = await _editable(id);
    if (!allowDraftOverage) await validatePeriod(plan);
  }
}

Result<DistributionResult> previewPlan(
  List<PlanBranchLimitRecord> limits,
  List<PlanIncomeRecord> incomes, {
  Money additional = Money.zero,
  bool advisory = false,
}) {
  var byPlan = additional;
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
  final total = byPlan + sumMoney(direct.values);
  return distributeIncome(
    advisory: advisory,
    income: byPlan,
    directIncome: direct,
    rules: [
      for (final limit in limits)
        DistributionRule(
          branchId: limit.branchId,
          obligation:
              Carry.decode(limit.carrySpec)?.obligation(total) ?? Money.zero,
          mode: LimitMode.values.firstWhere(
            (m) => m.sqlValue == limit.limitMode,
          ),
          value: limit.limitValue,
        ),
    ],
  );
}
