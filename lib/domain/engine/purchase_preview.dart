import 'package:rasid/core/money/money.dart';

typedef EntryBudget = ({
  String icon,
  String color,
  String name,
  Money limit,
  Money used,
  int alert,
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
