import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/domain/engine/distribution_engine.dart';
import 'package:rasid/domain/enums/database_enums.dart';

/// Return an exact decimal field value, without display separators.
String fieldAmount(int value) =>
    '${value ~/ 100}.${(value % 100).toString().padLeft(2, '0')}';
int? parseField(String text) => switch (Money.parse(Language.input(text))) {
  Success<Money>(:final value) => value.value,
  _ => null,
};

/// Floor to whole piastres / basis points when changing unit.
int? convertLimit(int value, LimitMode target, Money income) {
  if (income.value <= 0 || target == LimitMode.remainder) return null;
  if (target == LimitMode.percent) {
    return (BigInt.from(value) *
            BigInt.from(10000) ~/
            BigInt.from(income.value))
        .toInt();
  }
  if (value > 10000) return null;
  final result = distributeIncome(
    income: income,
    rules: [
      DistributionRule(
        branchId: 'preview',
        mode: LimitMode.percent,
        value: value,
      ),
    ],
  );
  return result is Success<DistributionResult>
      ? result.value.limits['preview']!.value
      : null;
}
