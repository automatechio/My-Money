import 'package:drift/drift.dart' show Variable;
import 'package:rasid/core/money/money.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/purchase_preview.dart';

typedef BudgetSelection = ({DateTime day, String? editing});
Stream<Map<String, EntryBudget>> watchEntryBudgets(
  AppDatabase db,
  BudgetSelection selection,
) {
  final day = selection.day.toIso8601String().substring(0, 10);
  return db
      .customSelect(
        '''
SELECT b.id,l.name,l.icon,l.color,l.alert_at_bp,l.effective_limit,
COALESCE((SELECT SUM(-e.amount) FROM entries e
 WHERE e.branch_id=b.id AND e.deleted_at IS NULL
 AND e.kind IN ('purchase','fee','income','adjustment') AND e.id<>?
 AND e.occurred_at>=strftime('%s',p.period_start,'utc')*1000
 AND e.occurred_at<strftime('%s',p.period_end,'+1 day','utc')*1000),0) AS used
FROM monthly_plans p JOIN plan_branch_limits l ON p.id=l.plan_id
 JOIN branches b ON l.branch_id=b.id
WHERE p.status='active' AND ? BETWEEN p.period_start AND p.period_end
 AND (p.rules_version>=2 OR l.kind<>'save') ORDER BY l.sort_order
''',
        variables: [
          Variable.withString(selection.editing ?? ''),
          Variable.withString(day),
        ],
        readsFrom: {
          db.entries,
          db.branches,
          db.monthlyPlans,
          db.planBranchLimits,
        },
      )
      .watch()
      .asyncMap((rows) async {
        final repo = PlanRepository(db);
        final p = await repo.budgetAt(selection.day);
        final b = (p?.rulesVersion ?? 0) >= 2
            ? await repo.book(p!, exclude: selection.editing)
            : null;
        return {
          for (final r in rows)
            r.read<String>('id'): (
              name: r.read<String>('name'),
              icon: r.read<String>('icon'),
              color: r.read<String>('color'),
              limit:
                  b?.slots[r.read<String>('id')]?.limit ??
                  Money.piastres(r.read<int>('effective_limit')),
              used:
                  b?.slots[r.read<String>('id')]?.used ??
                  Money.piastres(r.read<int>('used')),
              alert: r.read<int>('alert_at_bp'),
            ),
        };
      });
}
