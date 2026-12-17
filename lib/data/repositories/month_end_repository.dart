import 'package:drift/drift.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/branch_repository.dart';
import 'package:rasid/data/repositories/drift_transfer_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/repositories/transfer_repository.dart';

typedef MonthAction = ({
  String id,
  String name,
  String icon,
  String color,
  String rule,
  String? destination,
  Money remaining,
});
typedef MonthReview = ({
  String id,
  String end,
  int onBudget,
  Money saved,
  Money? previousSaved,
  Money overspend,
  String? biggest,
  List<MonthAction> actions,
});

class MonthEndRepository extends PlanStore {
  const MonthEndRepository(super.db);
  Money _saved(List<BranchUsage> rows) => rows
      .where((r) => r.kind == 'save')
      .fold(Money.zero, (sum, r) => sum + (r.slot?.remaining ?? r.used));
  Future<MonthReview> review(String id) async {
    final plans = PlanRepository(db);
    final current = await (db.select(
      db.monthlyPlans,
    )..where((p) => p.id.equals(id))).getSingle();
    final last =
        await (db.select(db.monthlyPlans)
              ..where(
                (p) =>
                    p.periodEnd.isSmallerThanValue(current.periodStart) &
                    p.status.equals('closed'),
              )
              ..orderBy([(p) => OrderingTerm.desc(p.periodEnd)])
              ..limit(1))
            .getSingleOrNull();
    final rows = await plans.watchUsage(id).first;
    final branches = await plans.limits(id).first;
    final rules = {for (final row in branches) row.branchId: row};
    final actions = <MonthAction>[];
    String? biggest;
    var max = Money.zero;
    var onBudget = 0;
    for (final row in rows) {
      final rule = rules[row.id]!;
      final remaining = row.slot != null && row.kind == 'save'
          ? Money.zero
          : row.limit - row.used;
      if (!remaining.isNegative) {
        onBudget++;
      } else if (-remaining.compareTo(-max) > 0) {
        max = -remaining;
        biggest = row.name;
      }
      actions.add((
        id: row.id,
        name: row.name,
        icon: row.icon,
        color: row.color,
        rule: rule.monthEndRule,
        destination: rule.linkedContainerId,
        remaining: remaining,
      ));
    }
    return (
      id: id,
      end: current.periodEnd,
      onBudget: onBudget,
      saved: _saved(rows),
      previousSaved: last == null
          ? null
          : _saved(await plans.watchUsage(last.id).first),
      overspend: max,
      biggest: biggest,
      actions: actions,
    );
  }

  Future<Result<String>> close(
    MonthReview preview,
    Map<String, String> sources,
  ) => write(() async {
    final current = await (db.select(
      db.monthlyPlans,
    )..where((p) => p.id.equals(preview.id))).getSingle();
    require(current.status == 'active', const ConflictFailure());
    final fresh = await review(preview.id);
    require(
      fresh.actions.length == preview.actions.length &&
          fresh.actions.every(preview.actions.contains),
      const ConflictFailure(),
    );
    final end = DateTime.parse(current.periodEnd);
    final start = DateTime(end.year, end.month, end.day + 1);
    final plans = PlanRepository(db);
    final next = await (db.select(
      db.monthlyPlans,
    )..where((p) => p.periodStart.equals(planDate(start)))).getSingleOrNull();
    require(next == null || next.status == 'draft', const ConflictFailure());
    // Carry only the month's own rules into a new draft. Copying every
    // branch in the library would resurrect removed or unrelated branches.
    final nextId =
        next?.id ??
        _unwrap(
          await plans.create(
            start,
            rules: await plans.rulesFor(current.id, activeOnly: true),
          ),
        );
    final transfer = DriftTransferRepository(db, clock: db.clock, ids: db.ids);
    for (final action in fresh.actions) {
      if (action.rule == 'rollover' && !action.remaining.isZero) {
        final limit =
            await (db.select(db.planBranchLimits)..where(
                  (l) => l.planId.equals(nextId) & l.branchId.equals(action.id),
                ))
                .getSingleOrNull();
        require(limit != null && limit.carriedIn == 0, const ConflictFailure());
        final effective =
            Money.piastres(limit!.computedLimit) + action.remaining;
        await (db.update(
          db.planBranchLimits,
        )..where((l) => l.id.equals(limit.id))).write(
          PlanBranchLimitsCompanion(
            carriedIn: Value(action.remaining.value),
            effectiveLimit: Value(effective.value),
            updatedAt: Value(now),
          ),
        );
      }
      if (action.rule == 'move_to_savings' && action.remaining.value > 0) {
        final source = sources[action.id], destination = action.destination;
        require(source != null && destination != null);
        final target = await (db.select(
          db.containers,
        )..where((w) => w.id.equals(destination!))).getSingle();
        require(target.currency == 'EGP');
        final candidates = await transfer.savingsFor(destination!).first;
        final tag = candidates.containsKey(action.id)
            ? action.id
            : candidates.length == 1
            ? candidates.keys.first
            : null;
        _unwrap(
          await transfer.create(
            TransferDraft(
              from: source!,
              to: destination,
              amount: action.remaining,
              date: now,
              savingsId: tag,
            ),
          ),
        );
      }
    }
    await (db.update(
      db.monthlyPlans,
    )..where((p) => p.id.equals(current.id))).write(
      MonthlyPlansCompanion(
        status: const Value('closed'),
        closedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    return nextId;
  });
  String _unwrap(Result<String> result) => switch (result) {
    Success<String>(:final value) => value,
    FailureResult<String>(:final failure) => throw PlanAbort(failure),
  };
}
