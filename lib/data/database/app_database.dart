import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/ids/id_generator.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/converters/utc_milliseconds.dart';
import 'package:rasid/data/database/indexes.dart';
import 'package:rasid/data/database/tables/schema_tables.dart';
import 'package:rasid/domain/engine/carry.dart';
import 'package:rasid/domain/engine/distribution_engine.dart';
import 'package:rasid/domain/enums/database_enums.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Containers,
    Entries,
    Reconciliations,
    Categories,
    Branches,
    MonthlyPlans,
    PlanBranchLimits,
    PlanIncomes,
    CategoryBranchMap,
    Settings,
    NotificationEvents,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(
    super.executor, {
    this.clock = const SystemAppClock(),
    this.ids = const UuidIdGenerator(),
  });
  factory AppDatabase.open(File file) =>
      AppDatabase(NativeDatabase.createInBackground(file));
  final AppClock clock;
  final IdGenerator ids;
  @override
  int get schemaVersion => 4;
  static const phaseEColumns = {
    'monthly_plans': 'closing_report',
    'plan_branch_limits': 'carry_spec',
  };
  static const phaseDColumns = {
    'entries': {'coverage', 'installment', 'item_extra'},
    'monthly_plans': {'rules_version'},
    'plan_branch_limits': {'schedule', 'sum_items'},
  };

  static const snapshotColumns = [
    'name',
    'icon',
    'color',
    'kind',
    'month_end_rule',
    'alert_at_bp',
    'linked_container_id',
  ];

  Future<void> backfillSnapshots() async {
    final names = snapshotColumns.join(',');
    await customStatement(
      'UPDATE plan_branch_limits SET ($names) = (SELECT $names FROM branches WHERE branches.id = plan_branch_limits.branch_id)',
    );
    if ((await customSelect(
          "SELECT id FROM plan_branch_limits WHERE trim(name)='' LIMIT 1",
        ).get()).isNotEmpty ||
        (await customSelect('PRAGMA foreign_key_check').get()).isNotEmpty) {
      throw StateError('Invalid branch snapshot');
    }
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => transaction(() async {
      await m.createAll();
      for (final sql in databaseIndexes) {
        await customStatement(sql);
      }
      await _seed();
    }),
    onUpgrade: (m, from, to) async {
      if (from < 1 || from > 3 || to != 4) {
        throw StateError('Unsupported migration $from to $to');
      }
      await transaction(() async {
        if (from == 1) {
          for (final c in planBranchLimits.$columns.where(
            (c) => snapshotColumns.contains(c.$name),
          )) {
            await m.addColumn(planBranchLimits, c);
          }
          await backfillSnapshots();
        }
        for (final table in allTables) {
          for (final column in table.$columns) {
            if (phaseEColumns[table.actualTableName] == column.$name ||
                from < 3 &&
                    (phaseDColumns[table.actualTableName]?.contains(
                          column.$name,
                        ) ??
                        false)) {
              await m.addColumn(table, column);
            }
          }
        }
      });
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
      await enableGuidance();
      if (kDebugMode) {
        final problems = await integrityChecks();
        if (problems.values.any((count) => count != 0)) {
          throw StateError('Database integrity check failed: $problems');
        }
        final planProblems = await planLimitIssues();
        if (planProblems != 0) {
          debugPrint(
            'Database plan integrity warning: $planProblems affected plan(s).',
          );
        }
      }
    },
  );

  Future<void> _seed() async {
    final now = clock.nowUtc();
    await into(settings).insert(SettingsCompanion.insert(updatedAt: now));
    const branchSeeds = <(String, String, String, int?)>[
      ('Savings', 'save', 'percent', 2000),
      ('Rent', 'bills', 'fixed', 0),
      ('Bills', 'bills', 'fixed', 0),
      ('Subscriptions', 'bills', 'fixed', 0),
      ('Food', 'spend', 'percent', 2500),
      ('Transport', 'spend', 'percent', 1000),
      ('Spending', 'spend', 'percent', 1500),
      ('Fun', 'spend', 'remainder', null),
    ];
    final branchIds = <String, String>{};
    for (final (index, seed) in branchSeeds.indexed) {
      final id = ids.next();
      branchIds[seed.$1] = id;
      await into(branches).insert(
        BranchesCompanion.insert(
          id: id,
          name: seed.$1,
          icon: seed.$1.toLowerCase(),
          color: '#6B3FE7',
          kind: seed.$2,
          limitMode: seed.$3,
          limitValue: Value(seed.$4),
          sortOrder: Value(index),
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    const seeds = <(String, String, String, String?)>[
      ('Food & Groceries', 'out', 'food', 'Food'),
      ('Transport', 'out', 'transport', 'Transport'),
      ('Bills & Utilities', 'out', 'bills', 'Bills'),
      ('Subscriptions', 'out', 'subscriptions', 'Subscriptions'),
      ('Shopping', 'out', 'shopping', 'Spending'),
      ('Health', 'out', 'health', 'Spending'),
      ('Entertainment', 'out', 'entertainment', 'Fun'),
      ('Fees & Charges', 'out', 'fees', 'Spending'),
      ('Salary', 'in', 'salary', null),
      ('Freelance', 'in', 'freelance', null),
      ('Transfer', 'both', 'transfer', null),
      ('Adjustment', 'both', 'adjustment', null),
      ('Other', 'both', 'other', null),
    ];
    for (final (index, seed) in seeds.indexed) {
      final id = ids.next();
      await into(categories).insert(
        CategoriesCompanion.insert(
          id: id,
          name: seed.$1,
          direction: Value(seed.$2),
          icon: seed.$3,
          color: '#6B3FE7',
          sortOrder: Value(index),
          createdAt: now,
          updatedAt: now,
        ),
      );
      final branch = seed.$4;
      if (branch != null) {
        await into(categoryBranchMap).insert(
          CategoryBranchMapCompanion.insert(
            categoryId: id,
            branchId: branchIds[branch]!,
            updatedAt: now,
          ),
        );
      }
    }
  }

  /// Counts invariant violations without exposing financial details to logs.
  Future<Map<String, int>> integrityChecks() async {
    const checks = <String, String>{
      'balances': 'SELECT c.id FROM containers c LEFT JOIN entries e ON e.container_id = c.id AND e.deleted_at IS NULL GROUP BY c.id HAVING c.cached_balance != COALESCE(SUM(e.amount), 0)',
      'opening': "SELECT c.id FROM containers c LEFT JOIN entries e ON e.container_id = c.id AND e.kind = 'opening' AND e.deleted_at IS NULL GROUP BY c.id HAVING COUNT(e.id) != 1",
      'transfers': "SELECT transfer_group_id FROM entries WHERE transfer_group_id IS NOT NULL AND kind IN ('transfer_out','transfer_in') AND deleted_at IS NULL GROUP BY transfer_group_id HAVING COUNT(*) != 2",
    };
    final result = <String, int>{};
    for (final entry in checks.entries) {
      result[entry.key] = (await customSelect(entry.value).get()).length;
    }
    return result;
  }

  /// Only open v2 periods change policy. Never rewrite a closed snapshot.
  Future<void> enableGuidance() => transaction(() async {
    final old =
        await (select(monthlyPlans)..where(
              (p) =>
                  p.rulesVersion.equals(2) & p.status.isIn(['draft', 'active']),
            ))
            .get();
    for (final period in old) {
      final next = period.copyWith(rulesVersion: 3);
      // Old underfunded drafts stored zero for every branch, even fixed ones.
      if (period.status == 'draft') {
        await _auditLimits([next], refreshDraft: true);
      }
      await (update(monthlyPlans)..where((p) => p.id.equals(period.id))).write(
        const MonthlyPlansCompanion(rulesVersion: Value(3)),
      );
    }
  });

  Future<int> planLimitIssues() async {
    final plans = await (select(
      monthlyPlans,
    )..where((p) => p.status.equals('active'))).get();
    return _auditLimits(plans);
  }

  Future<int> _auditLimits(
    List<MonthlyPlanRecord> plans, {
    bool refreshDraft = false,
  }) async {
    var issues = 0;
    for (final plan in plans) {
      final limits = await (select(
        planBranchLimits,
      )..where((l) => l.planId.equals(plan.id))).get();
      final incomes = await (select(
        planIncomes,
      )..where((i) => i.planId.equals(plan.id))).get();
      final rules = <DistributionRule>[];
      var invalid = false;
      for (final limit in limits) {
        final mode = LimitMode.values
            .where((value) => value.sqlValue == limit.limitMode)
            .firstOrNull;
        if (mode == null) {
          invalid = true;
          break;
        }
        rules.add(
          DistributionRule(
            branchId: limit.branchId,
            obligation:
                Carry.decode(limit.carrySpec)
                    ?.obligation(Money.piastres(plan.totalIncome)) ??
                Money.zero,
            mode: mode,
            value: limit.limitValue,
          ),
        );
      }
      var byPlan = BigInt.zero;
      var total = BigInt.zero;
      final direct = <String, BigInt>{};
      for (final income in incomes) {
        final amount = BigInt.from(income.amount);
        total += amount;
        if (amount <= BigInt.zero) {
          invalid = true;
          break;
        }
        if (income.distribution == 'by_plan' && income.targetBranchId == null) {
          byPlan += amount;
        } else if (income.distribution == 'single_branch' &&
            income.targetBranchId != null) {
          final target = income.targetBranchId!;
          direct[target] = (direct[target] ?? BigInt.zero) + amount;
        } else {
          invalid = true;
          break;
        }
      }
      if (invalid ||
          total != BigInt.from(plan.totalIncome) ||
          !byPlan.isValidInt ||
          direct.values.any((value) => !value.isValidInt)) {
        issues++;
        continue;
      }
      final result = distributeIncome(
        advisory: plan.rulesVersion == 3,
        income: Money.fromExactPiastres(byPlan),
        rules: rules,
        directIncome: {
          for (final entry in direct.entries)
            entry.key: Money.fromExactPiastres(entry.value),
        },
      );
      if (refreshDraft &&
          result is Success<DistributionResult> &&
          result.value.pending) {
        for (final limit in limits) {
          final target = result.value.limits[limit.branchId]!;
          final effective = target + Money.piastres(limit.carriedIn);
          await (update(
            planBranchLimits,
          )..where((l) => l.id.equals(limit.id))).write(
            PlanBranchLimitsCompanion(
              computedLimit: Value(target.value),
              effectiveLimit: Value(effective.value),
            ),
          );
        }
        continue;
      }
      if (result is! Success<DistributionResult> ||
          limits.any(
            (limit) =>
                result.value.limits[limit.branchId]?.value !=
                    limit.computedLimit ||
                BigInt.from(limit.computedLimit) +
                        BigInt.from(limit.carriedIn) !=
                    BigInt.from(limit.effectiveLimit),
          )) {
        issues++;
      }
    }
    return issues;
  }
}
