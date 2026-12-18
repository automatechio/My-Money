part of 'plan_repository.dart';

typedef OutsideExpense = ({EntryRecord entry, String wallet, String currency});
Money outsideTotal(List<OutsideExpense> items) => items
    .where((r) => r.currency == 'EGP')
    .fold(Money.zero, (sum, r) => sum - Money.piastres(r.entry.amount));

typedef BranchUsage = ({
  String id,
  String name,
  String kind,
  String icon,
  String color,
  int alertAtBp,
  BudgetSlot? slot,
  Money limit,
  Money used,
  BranchProgress progress,
});

const usageSql = """
SELECT b.id,l.name,l.kind,l.icon,l.color,l.alert_at_bp,l.effective_limit,
 COALESCE(SUM(CASE
 WHEN l.kind='save' THEN CASE WHEN e.kind='transfer_in' AND (l.linked_container_id IS NULL OR e.container_id=l.linked_container_id) THEN e.amount ELSE 0 END
 WHEN l.kind='debt' AND e.kind='transfer_out' THEN -e.amount
 WHEN e.kind IN ('purchase','fee','income','adjustment') THEN -e.amount
 ELSE 0 END),0) AS used
 FROM plan_branch_limits l JOIN branches b ON b.id=l.branch_id
 LEFT JOIN entries e ON e.branch_id=b.id AND e.deleted_at IS NULL
 AND e.occurred_at>=? AND e.occurred_at<?
 WHERE l.plan_id=? GROUP BY l.id ORDER BY l.sort_order,b.id
""";

mixin PlanUsageQueries on PlanStore {
  Future<(DateTime, DateTime)> _period(String id) async {
    final row = await (db.select(
      db.monthlyPlans,
    )..where((p) => p.id.equals(id))).getSingle();
    return (DateTime.parse(row.periodStart), DateTime.parse(row.periodEnd));
  }

  List<Variable<int>> _bounds(DateTime start, DateTime end) => [
    Variable.withInt(start.millisecondsSinceEpoch),
    Variable.withInt(
      DateTime(end.year, end.month, end.day + 1).millisecondsSinceEpoch,
    ),
  ];
  Stream<List<BranchUsage>> watchUsage(String planId) async* {
    final (start, end) = await _period(planId);
    yield* db
        .customSelect(
          usageSql,
          variables: [..._bounds(start, end), Variable.withString(planId)],
          readsFrom: {
            db.branches,
            db.entries,
            db.planBranchLimits,
            db.monthlyPlans,
          },
        )
        .watch()
        .asyncMap((rows) async {
          final plan = await (db.select(
            db.monthlyPlans,
          )..where((p) => p.id.equals(planId))).getSingleOrNull();
          final book = (plan?.rulesVersion ?? 0) >= 2
              ? await PlanRepository(db).book(plan!)
              : null;
          return rows.map((r) {
            final slot = book?.slots[r.read<String>('id')];
            final used = slot?.used ?? Money.piastres(r.read<int>('used')),
                limit =
                    slot?.limit ??
                    Money.piastres(r.read<int>('effective_limit'));
            final reserved = slot != null && r.read<String>('kind') == 'save';
            final alert = r.read<int>('alert_at_bp');
            return (
              slot: slot,
              id: r.read<String>('id'),
              name: r.read<String>('name'),
              kind: r.read<String>('kind'),
              icon: r.read<String>('icon'),
              color: r.read<String>('color'),
              alertAtBp: alert,
              limit: limit,
              used: used,
              progress: branchProgress(
                limit: reserved ? slot.base : limit,
                used: reserved ? slot.saved : used,
                start: start,
                end: end,
                today: db.clock.nowLocal(),
                alertAtBp: alert,
              ),
            );
          }).toList();
        });
  }

  Stream<List<OutsideExpense>> watchUnplanned(String id) async* {
    final (start, end) = await _period(id);
    final e = db.entries, c = db.containers;
    final plan = await (db.select(
      db.monthlyPlans,
    )..where((p) => p.id.equals(id))).getSingle();
    final outside = plan.rulesVersion == 1
        ? e.branchId.isNull()
        : e.branchId.isNull() |
              e.branchId.isNotInQuery(
                db.selectOnly(db.planBranchLimits)
                  ..addColumns([db.planBranchLimits.branchId])
                  ..where(db.planBranchLimits.planId.equals(id)),
              );
    final query =
        db.select(e).join([innerJoin(c, c.id.equalsExp(e.containerId))])
          ..where(
            e.deletedAt.isNull() &
                outside &
                e.kind.isIn(['purchase', 'fee']) &
                e.occurredAt.isBiggerOrEqualValue(
                  start.millisecondsSinceEpoch,
                ) &
                e.occurredAt.isSmallerThanValue(
                  DateTime(
                    end.year,
                    end.month,
                    end.day + 1,
                  ).millisecondsSinceEpoch,
                ),
          )
          ..orderBy([OrderingTerm.desc(e.occurredAt)]);
    yield* query.watch().map(
      (rows) => rows
          .map(
            (r) => (
              entry: r.readTable(e),
              wallet: r.readTable(c).name,
              currency: r.readTable(c).currency,
            ),
          )
          .toList(),
    );
  }

  Stream<List<EntryRecord>> tagged(String id, String branch) async* {
    final (start, end) = await _period(id);
    yield* (db.select(db.entries)
          ..where(
            (e) =>
                e.branchId.equals(branch) &
                e.deletedAt.isNull() &
                e.occurredAt.isBiggerOrEqualValue(
                  start.millisecondsSinceEpoch,
                ) &
                e.occurredAt.isSmallerThanValue(
                  DateTime(
                    end.year,
                    end.month,
                    end.day + 1,
                  ).millisecondsSinceEpoch,
                ),
          )
          ..orderBy([(e) => OrderingTerm.desc(e.occurredAt)]))
        .watch();
  }
}

({Money left, Money available}) budgetTotals(
  List<BranchUsage> rows,
  Money total,
  Money unplanned,
) {
  var left = total - unplanned,
      available = rows.any((r) => r.slot != null) ? total - unplanned : total;
  for (final row in rows) {
    if (row.slot != null) {
      // Carry is added separately from new income.
      final credit = row.slot!.carry;
      left += credit;
      available += credit;
    }
    left = left - row.used;
    available = available - row.limit;
  }
  return (left: left, available: available);
}
