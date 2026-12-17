// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/strings/ledger_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/domain/engine/purchase_preview.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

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
          Text(LedgerStrings.budget.tr, style: style),
          MoneyText(money: preview.left, style: style),
          if (preview.after != null) ...[
            Text(LedgerStrings.after.tr, style: style),
            MoneyText(money: preview.after!, style: style),
          ],
          if (preview.over || preview.alert)
            Text(
              preview.over ? LedgerStrings.over.tr : LedgerStrings.alert.tr,
              style: style,
            ),
        ],
      ),
    );
  }
}
