import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/branch_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/carry.dart';
import 'package:rasid/domain/engine/distribution_engine.dart';
import 'package:rasid/domain/engine/installment.dart';

typedef Json = Map<String, Object?>;
typedef Choice = ({CarryMode mode, int bp, String target});

class MonthAction {
  MonthAction(this.data);
  final Json data;
  String get id => data['id']! as String;
  String get name => data['name']! as String;
  String get rule => data['rule']! as String;
  Money money(String field) => Money.piastres(data[field]! as int);
  Money get remaining => money('remaining');
  List<Installment> get dues => Installment.decode(data['dues']! as String);
  Carry carry(MonthReview r, Choice choice) =>
      Carry(r.id, id, choice.mode, remaining, r.income, choice.bp, dues);
}

class MonthReview {
  MonthReview(
    this.data, {
    this.closed = false,
    this.targets = const [],
    this.deposits = const [],
    this.next,
    this.funds = Money.zero,
  });
  final Json data;
  final bool closed;
  final MonthlyPlanRecord? next;
  final List<PlanIncomeRecord> deposits;
  final List<PlanBranchLimitRecord> targets;
  Result<DistributionResult> forecast(Map<String, Choice> choices) {
    final changes = <String, Carry>{};
    for (final a in actions) {
      final c = choices[a.id];
      if (c != null && c.mode != CarryMode.archive) {
        changes[c.target] = a.carry(this, c);
      }
    }
    final rows = [
      for (final l in targets)
        if (changes[l.branchId] case final spec?)
          l.copyWith(carrySpec: Value(spec.encode()))
        else
          l,
    ];
    return previewPlan(rows, deposits, advisory: next?.rulesVersion == 3);
  }

  final Money funds;
  String get id => data['id']! as String;
  String get end => data['end']! as String;
  Money get income => Money.piastres(data['income']! as int);
  Money get saved => Money.piastres(data['saved']! as int);
  List<MonthAction> get actions =>
      (data['rows']! as List).cast<Json>().map(MonthAction.new).toList();
  String get revision => jsonEncode([
    data,
    next?.toString(),
    deposits.map((d) => d.toString()).toList(),
    targets.map((r) => r.toString()).toList(),
    funds.value,
  ]);
  Money get nextIncome => Money.piastres(next?.totalIncome ?? 0);
}

class MonthEndRepository extends PlanStore {
  const MonthEndRepository(super.db);
  Future<MonthReview> review(String id) async {
    final plans = PlanRepository(db);
    final p = await (db.select(
      db.monthlyPlans,
    )..where((p) => p.id.equals(id))).getSingle();
    if (p.closingReport != null) {
      return MonthReview(jsonDecode(p.closingReport!) as Json, closed: true);
    }
    final start = DateTime.parse(p.periodStart),
        end = DateTime.parse(p.periodEnd);
    final boundary = DateTime(end.year, end.month, end.day + 1);
    final next =
        await (db.select(db.monthlyPlans)
              ..where((p) => p.periodStart.equals(planDate(boundary))))
            .getSingleOrNull();
    final rows = await plans.watchUsage(id).first;
    final limits = {
      for (final l in await plans.limits(id).first) l.branchId: l,
    };
    final outside = outsideTotal(await plans.watchUnplanned(id).first);
    // A deposit belongs to its selected period even when paid early.
    // Opening balances and unrelated transfers never enter a plan report.
    final incomeIds = (await plans.incomes(id).first).map((i) => i.entryId);
    final entries =
        await (db.select(db.entries)
              ..where(
                (e) =>
                    e.deletedAt.isNull() &
                    (e.id.isIn(incomeIds) |
                        ((e.kind.isIn(['purchase', 'fee']) |
                                e.branchId.isNotNull()) &
                            e.occurredAt.isBiggerOrEqualValue(
                              start.millisecondsSinceEpoch,
                            ) &
                            e.occurredAt.isSmallerThanValue(
                              boundary.millisecondsSinceEpoch,
                            ))),
              )
              ..orderBy([(e) => OrderingTerm.asc(e.id)]))
            .get();
    final actions = <Json>[];
    for (final r in rows) {
      final slot = r.slot;
      final dues = <Installment>[];
      if (slot != null) {
        for (final i in slot.items) {
          final amount = slot.outstanding(i);
          if (amount.value <= 0) continue;
          dues.add(
            Installment(
              id: i.id.startsWith('due:') ? i.id : 'due:$id:${r.id}:${i.id}',
              name: i.name,
              amount: amount,
              anchor: i.due(start, end)!,
              every: 0,
              remind: i.remind,
            ),
          );
        }
        dues.sort((a, b) => a.anchor.compareTo(b.anchor));
      }
      actions.add({
        'id': r.id,
        'name': r.name,
        'kind': r.kind,
        'rule': limits[r.id]!.monthEndRule,
        'target': limits[r.id]!.computedLimit,
        'carry': limits[r.id]!.carriedIn,
        'adjustment': (r.limit - (slot?.base ?? r.limit)).value,
        'used': r.used.value,
        'remaining': (r.limit - r.used).value,
        'dues': Installment.encode(dues),
      });
    }
    final last =
        await (db.select(db.monthlyPlans)
              ..where(
                (m) =>
                    m.status.equals('closed') &
                    m.periodEnd.isSmallerThanValue(p.periodStart),
              )
              ..orderBy([(m) => OrderingTerm.desc(m.periodEnd)])
              ..limit(1))
            .getSingleOrNull();
    Money saved(List<BranchUsage> usage) => sumMoney(
      usage.where((r) => r.kind == 'save').map((r) => r.slot?.saved ?? r.used),
    );
    final previous = last == null
        ? null
        : last.closingReport != null
        ? (jsonDecode(last.closingReport!) as Json)['saved']
        : saved(await plans.watchUsage(last.id).first).value;
    final funds = await availableAt(boundary);
    return MonthReview(
      {
        'version': 1,
        'id': id,
        'end': p.periodEnd,
        'start': p.periodStart,
        'income': p.totalIncome,
        'outside': outside.value,
        'saved': saved(rows).value,
        'previous': previous,
        'rows': actions,
        'entries': [
          for (final e in entries)
            [e.id, e.amount, e.branchId, e.installment, e.coverage],
        ],
        'decisions': <String, Object?>{},
      },
      closed: p.status == 'closed',
      next: next,
      deposits: next == null ? [] : await plans.incomes(next.id).first,
      targets: next == null ? [] : await plans.limits(next.id).first,
      funds: funds,
    );
  }

  Future<Money> availableAt(DateTime boundary) async {
    final n = await db
        .customSelect(
          '''SELECT coalesce(sum(e.amount),0) AS balance FROM entries e
 JOIN containers w ON w.id=e.container_id
 LEFT JOIN plan_incomes i ON i.entry_id=e.id LEFT JOIN monthly_plans p ON p.id=i.plan_id
 WHERE e.deleted_at IS NULL AND w.currency='EGP' AND w.is_archived=0 AND e.occurred_at<? AND (p.id IS NULL OR p.period_start<?)''',
          variables: [
            Variable.withInt(boundary.millisecondsSinceEpoch),
            Variable.withString(planDate(boundary)),
          ],
        )
        .getSingle();
    return Money.piastres(n.read<int>('balance'));
  }

  // Compatibility for callers explicitly requesting the previous copy-and-roll workflow.
  Future<Result<String>> close(
    MonthReview preview,
    Map<String, String> sources,
  ) => settle(preview, {
    for (final a in preview.actions)
      if (a.rule == 'rollover' && a.remaining.value > 0)
        (a.id): (mode: CarryMode.funded, bp: 10000, target: a.id),
  }, copy: true);

  Future<Result<String>> settle(
    MonthReview preview,
    Map<String, Choice> choices, {
    bool copy = false,
  }) => write(() async {
    final p = await (db.select(
      db.monthlyPlans,
    )..where((p) => p.id.equals(preview.id))).getSingle();
    require(p.status == 'active', const ConflictFailure());
    final fresh = await review(p.id);
    require(fresh.revision == preview.revision, const ConflictFailure());
    final decisions = <String, Json>{};
    var cash = Money.zero;
    final taken = <String>{};
    for (final entry in choices.entries) {
      final c = entry.value;
      if (c.mode == CarryMode.archive) continue;
      final row = fresh.actions.where((a) => a.id == entry.key).firstOrNull;
      require(row != null && row.remaining.value > 0 && taken.add(c.target));
      final spec = row!.carry(fresh, c);
      final amount = spec.amount(fresh.nextIncome);
      if (c.mode == CarryMode.funded) cash += amount;
      require(c.mode != CarryMode.fraction || amount.value > 0);
      decisions[row.id] = {'target': c.target, 'spec': spec.encode()};
    }
    if (!cash.isZero && cash.compareTo(fresh.funds) > 0) {
      throw PlanAbort(EarlyFundingFailure(cash - fresh.funds));
    }
    final plans = PlanRepository(db);
    var next = fresh.next;
    if (copy && next == null) {
      final d = DateTime.parse(p.periodEnd);
      final result = await plans.create(
        DateTime(d.year, d.month, d.day + 1),
        rules: await plans.rulesFor(p.id, activeOnly: true),
      );
      if (result is FailureResult<String>) throw PlanAbort(result.failure);
      next = (await plans.watchPlans().first).singleWhere(
        (r) => r.id == (result as Success<String>).value,
      );
    }
    if (next != null && decisions.isNotEmpty) {
      require(next.status == 'draft', const ConflictFailure());
      for (final d in decisions.values) {
        await plans.attachCarry(
          next,
          d['target']! as String,
          Carry.decode(d['spec']! as String)!,
        );
      }
      await plans.recalculateCarry(next.id, draft: next.totalIncome == 0);
    }
    final report = {
      ...fresh.data,
      'decisions': decisions,
      'next': next?.id,
      'nextIncome': next?.totalIncome,
    };
    await (db.update(db.monthlyPlans)..where((m) => m.id.equals(p.id))).write(
      MonthlyPlansCompanion(
        status: const Value('closed'),
        closingReport: Value(jsonEncode(report)),
        closedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    return next?.id ?? '';
  });
}
