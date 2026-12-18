import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/domain/enums/database_enums.dart';

/// Allocation rule. Fixed values are piastres, percentages are basis points.
final class DistributionRule {
  const DistributionRule({
    required this.branchId,
    required this.mode,
    required this.value,
    this.obligation = Money.zero,
  });
  final String branchId;
  final LimitMode mode;
  final int? value;
  final Money obligation;
}

/// All values are exact piastres. Targeted amounts are included in assigned.
final class DistributionResult {
  DistributionResult({
    required Map<String, Money> limits,
    required this.assigned,
    required this.unassigned,
    this.shortfall = Money.zero,
  }) : limits = Map.unmodifiable(limits);
  final Map<String, Money> limits;
  final Money assigned;
  final Money unassigned;

  /// Gap if every percentage were applied to the current income.
  final Money shortfall;
  bool get pending => !shortfall.isZero;
}

/// Distributes by-plan income, then adds direct income to its target branch.
/// Direct income is separate so it does not change other branches' limits.
Result<DistributionResult> distributeIncome({
  required Money income,
  required List<DistributionRule> rules,
  Map<String, Money> directIncome = const {},
  bool advisory = false,
}) {
  if (income.isNegative) return const FailureResult(ValidationFailure());
  final seen = <String>{};
  final amounts = <String, BigInt>{};
  DistributionRule? remainder;
  var assigned = BigInt.zero;
  for (final rule in rules) {
    if (rule.branchId.isEmpty || !seen.add(rule.branchId)) {
      return const FailureResult(ValidationFailure());
    }
    if (rule.obligation.isNegative) {
      return const FailureResult(ValidationFailure());
    }
    final extra = BigInt.from(rule.obligation.value);
    final value = rule.value;
    if (rule.mode == LimitMode.remainder) {
      if (value != null) return const FailureResult(ValidationFailure());
      if (remainder != null) {
        return const FailureResult(MultipleRemainderBranchesFailure());
      }
      remainder = rule;
      assigned += extra;
      continue;
    }
    if (value == null ||
        value < 0 ||
        (rule.mode == LimitMode.percent && value > 10000)) {
      return const FailureResult(ValidationFailure());
    }
    final amount = rule.mode == LimitMode.fixed
        ? BigInt.from(value)
        : (BigInt.from(income.value) * BigInt.from(value)) ~/
              BigInt.from(10000);
    assigned += amount + extra;
    amounts[rule.branchId] = amount + extra;
  }
  var remaining = BigInt.from(income.value) - assigned;
  var shortfall = Money.zero;
  if (remaining.isNegative) {
    final overage = -remaining;
    if (!overage.isValidInt) return const FailureResult(ValidationFailure());
    shortfall = Money.fromExactPiastres(overage);
    if (!advisory) return FailureResult(PlanOverAllocatedFailure(shortfall));
    // Preserve all fixed targets and commitments. Deferred components are
    // recalculated from the original rules when income changes.
    for (final rule in rules) {
      if (rule.mode != LimitMode.percent) continue;
      final obligation = BigInt.from(rule.obligation.value);
      assigned -= amounts[rule.branchId]! - obligation;
      amounts[rule.branchId] = obligation;
    }
    remaining = BigInt.from(income.value) - assigned;
  }
  if (remainder != null) {
    final rest = shortfall.isZero ? remaining : BigInt.zero;
    amounts[remainder.branchId] =
        rest + BigInt.from(remainder.obligation.value);
    assigned += rest;
    remaining -= rest;
  }
  for (final entry in directIncome.entries) {
    if (!seen.contains(entry.key) || entry.value.isNegative) {
      return const FailureResult(ValidationFailure());
    }
    amounts[entry.key] = amounts[entry.key]! + BigInt.from(entry.value.value);
    assigned += BigInt.from(entry.value.value);
  }
  if (!assigned.isValidInt ||
      amounts.values.any((amount) => !amount.isValidInt)) {
    return const FailureResult(ValidationFailure());
  }
  return Success(
    DistributionResult(
      limits: {
        for (final entry in amounts.entries)
          entry.key: Money.fromExactPiastres(entry.value),
      },
      assigned: Money.fromExactPiastres(assigned),
      unassigned: Money.fromExactPiastres(remaining),
      shortfall: shortfall,
    ),
  );
}
