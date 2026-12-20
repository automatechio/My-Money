import 'package:drift/drift.dart';
import 'package:rasid/core/constants/app_constants.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/drift_entry_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';

typedef ActivityQuery = ({
  String? containerId,
  String? branchId,
  EntryKind? kind,
  bool? incoming,
  DateTime? start,
  DateTime? end,
  String search,
  int limit,
});
typedef ActivityItem = ({
  LedgerEntry entry,
  Money balance,
  Money daily,
  String currency,
  String wallet,
  String? category,
  String? branch,
  bool archived,
  String day,
  String? planId,
  String? period,
  String? endDate,
  String? status,
});

/// Running balances use the full ledger. Daily sums use only matching rows.
class ActivityRepository {
  const ActivityRepository(this.db);
  final AppDatabase db;
  Stream<List<ActivityItem>> watch(
    ActivityQuery q, {
    String? id,
    bool unclassified = false,
  }) {
    final args = <Variable<Object>>[];
    final base = ['e.deleted_at IS NULL'];
    if (q.containerId != null) {
      base.add('e.container_id=?');
      args.add(Variable.withString(q.containerId!));
    }
    final where = <String>[];
    for (final (column, value) in [
      ('branch_id', q.branchId),
      ('kind', q.kind?.sqlValue),
      ('id', id),
    ]) {
      if (value != null) {
        where.add('$column=?');
        args.add(Variable.withString(value));
      }
    }
    if (unclassified) {
      where.add("branch_id IS NULL AND kind IN ('purchase','fee')");
    }
    if (q.start != null) {
      where.add('occurred_at>=?');
      args.add(Variable.withInt(q.start!.millisecondsSinceEpoch));
    }
    if (q.end != null) {
      where.add('occurred_at<?');
      args.add(Variable.withInt(q.end!.millisecondsSinceEpoch));
    }
    if (q.incoming != null) where.add(q.incoming! ? 'amount>0' : 'amount<0');
    if (q.search.isNotEmpty) {
      where.add("instr(lower(title || ' ' || COALESCE(note,'')),lower(?))>0");
      args.add(Variable.withString(q.search));
    }
    args.add(Variable.withInt(q.limit));
    return db
        .customSelect(
          '''
WITH ledger AS (
 SELECT e.*,c.name AS wallet,c.currency,c.is_archived,k.name AS category,COALESCE((SELECT l.name FROM plan_branch_limits l JOIN monthly_plans p ON p.id=l.plan_id WHERE l.branch_id=e.branch_id AND date(e.occurred_at/1000,'unixepoch','localtime') BETWEEN p.period_start AND p.period_end),b.name) AS branch,
 date(e.occurred_at/1000.0,'unixepoch','localtime') AS day,
 SUM(e.amount) OVER (PARTITION BY e.container_id ORDER BY e.occurred_at,e.id ROWS UNBOUNDED PRECEDING) AS running
 FROM entries e JOIN containers c ON c.id=e.container_id LEFT JOIN categories k ON k.id=e.category_id LEFT JOIN branches b ON b.id=e.branch_id
 WHERE ${base.join(' AND ')}
), page AS (
 SELECT *,SUM(amount) OVER (PARTITION BY day,currency) AS daily FROM ledger
 ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}
 ORDER BY occurred_at DESC,id DESC LIMIT ?
)
SELECT page.*,p.id AS budget_id,p.period_start AS period,p.period_end AS end_date,p.status AS budget_status
FROM page LEFT JOIN plan_incomes i ON i.id=page.plan_income_id
LEFT JOIN monthly_plans p ON p.id=COALESCE(i.plan_id,
 CASE WHEN page.currency='EGP' AND (page.kind IN ('purchase','fee') OR (page.kind='adjustment' AND page.amount<0))
 THEN (SELECT m.id FROM monthly_plans m WHERE m.status<>'draft'
 AND page.day BETWEEN m.period_start AND m.period_end ORDER BY m.period_start DESC LIMIT 1) END)
ORDER BY page.occurred_at DESC,page.id DESC
''',
          variables: args,
          readsFrom: {
            db.entries,
            db.containers,
            db.categories,
            db.branches,
            db.planBranchLimits,
            db.monthlyPlans,
            db.planIncomes,
          },
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              (
                planId: row.readNullable<String>('budget_id'),
                period: row.readNullable<String>('period'),
                endDate: row.readNullable<String>('end_date'),
                status: row.readNullable<String>('budget_status'),
                entry: mapLedgerEntry(db.entries.map(row.data)),
                balance: Money.piastres(row.read<int>('running')),
                daily: Money.piastres(row.read<int>('daily')),
                currency: row.read<String>('currency'),
                wallet: row.read<String>('wallet'),
                category: row.readNullable<String>('category'),
                branch: row.readNullable<String>('branch'),
                archived: row.read<int>('is_archived') != 0,
                day: row.read<String>('day'),
              ),
          ],
        );
  }
}

const ActivityQuery recent = (
  containerId: null,
  branchId: null,
  kind: null,
  incoming: null,
  start: null,
  end: null,
  search: '',
  limit: AppConstants.defaultPageSize,
);
