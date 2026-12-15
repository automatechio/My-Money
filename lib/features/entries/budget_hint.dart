// ignore_for_file: deprecated_member_use
import 'package:drift/drift.dart' show Variable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/strings/ledger_strings.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

typedef EntryBudget = ({String name, Money limit, Money used, int alert});
typedef BudgetSelection = ({DateTime day, String? editing});
final entryBudgets = StreamProvider.autoDispose
    .family<Map<String, EntryBudget>, BudgetSelection>((ref, selection) {
      final db = ref.watch(appDatabaseProvider);
      final day = selection.day.toIso8601String().substring(0, 10);
      return db
          .customSelect(
            '''
SELECT b.id,b.name,b.alert_at_bp,l.effective_limit,
COALESCE((SELECT SUM(-e.amount) FROM entries e
 WHERE e.branch_id=b.id AND e.deleted_at IS NULL
 AND e.kind IN ('purchase','fee','income','adjustment') AND e.id<>?
 AND e.occurred_at>=strftime('%s',p.period_start,'utc')*1000
 AND e.occurred_at<strftime('%s',p.period_end,'+1 day','utc')*1000),0) AS used
FROM monthly_plans p JOIN plan_branch_limits l ON p.id=l.plan_id
 JOIN branches b ON l.branch_id=b.id
WHERE p.status='active' AND ? BETWEEN p.period_start AND p.period_end
 AND b.kind<>'save' AND b.is_archived=0 ORDER BY l.sort_order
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
          .map(
            (rows) => {
              for (final r in rows)
                r.read<String>('id'): (
                  name: r.read<String>('name'),
                  limit: Money.piastres(r.read<int>('effective_limit')),
                  used: Money.piastres(r.read<int>('used')),
                  alert: r.read<int>('alert_at_bp'),
                ),
            },
          );
    });

({Money left, Money? after, bool alert, bool over}) previewPurchase(
  EntryBudget budget,
  Money amount,
) {
  final left = budget.limit - budget.used;
  final after = BigInt.from(left.value) - BigInt.from(amount.value);
  final used = BigInt.from(budget.used.value) + BigInt.from(amount.value);
  return (
    left: left,
    after: after.isValidInt ? Money.fromExactPiastres(after) : null,
    alert:
        used > BigInt.zero &&
        used * BigInt.from(10000) >=
            BigInt.from(budget.limit.value) * BigInt.from(budget.alert),
    over: after.isNegative,
  );
}

class BudgetHint extends StatelessWidget {
  const BudgetHint({required this.budget, required this.amount, super.key});
  final EntryBudget budget;
  final Money amount;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final preview = previewPurchase(budget, amount);
    final style = t.text.label.copyWith(
      color: preview.over
          ? t.color.error
          : preview.alert
          ? t.color.warning
          : t.color.textPrimary,
    );
    return Semantics(
      liveRegion: true,
      child: Wrap(
        spacing: t.space.sm,
        children: [
          Text(LedgerStrings.budget, style: style),
          MoneyText(money: preview.left, style: style),
          if (preview.after != null) ...[
            Text(LedgerStrings.after, style: style),
            MoneyText(money: preview.after!, style: style),
          ],
          if (preview.over || preview.alert)
            Text(
              preview.over ? LedgerStrings.over : LedgerStrings.alert,
              style: style,
            ),
        ],
      ),
    );
  }
}
