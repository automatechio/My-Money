import 'package:rasid/core/money/money.dart';

enum ProgressState { empty, normal, attention, warning, over }

typedef BranchProgress = ({
  Money used,
  Money remaining,
  Money safePerDay,
  Money aheadOfPace,
  int progressBp,
  int elapsedBp,
  ProgressState state,
});

abstract final class PlanPeriodCalculator {
  static ({DateTime start, DateTime end}) calculate(
    DateTime anchor,
    int startDay,
  ) {
    RangeError.checkValueInInterval(startDay, 1, 28);
    final month = anchor.month - (anchor.day < startDay ? 1 : 0);
    return (
      start: DateTime(anchor.year, month, startDay),
      end: DateTime(anchor.year, month + 1, startDay - 1),
    );
  }
}

// UTC calendar labels make the day count independent of DST shifts.
DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
BranchProgress branchProgress({
  required Money limit,
  required Money used,
  required DateTime start,
  required DateTime end,
  required DateTime today,
  int alertAtBp = 8000,
}) {
  final days = _day(end).difference(_day(start)).inDays + 1;
  if (days <= 0) throw ArgumentError.value(end, 'end');
  final day = _day(today).difference(_day(start)).inDays + 1;
  final elapsed = day.clamp(0, days);
  // Include today, including on the last day of the period.
  final left = (days - day + 1).clamp(0, days);
  final remaining = limit - used;
  final positive = limit.compareTo(Money.zero) > 0;
  final bp = positive
      ? (BigInt.from(used.value) *
                BigInt.from(10000) ~/
                BigInt.from(limit.value))
            .toInt()
      : used.compareTo(Money.zero) > 0
      ? 10001
      : 0;
  final expected = positive
      ? Money.fromExactPiastres(
          BigInt.from(limit.value) * BigInt.from(elapsed) ~/ BigInt.from(days),
        )
      : Money.zero;
  final state = used.compareTo(limit) > 0
      ? ProgressState.over
      : used.isZero
      ? ProgressState.empty
      : bp >= alertAtBp
      ? ProgressState.warning
      : bp >= 7000
      ? ProgressState.attention
      : ProgressState.normal;
  return (
    used: used,
    remaining: remaining,
    safePerDay: positive && left > 0 && remaining.compareTo(Money.zero) > 0
        ? remaining.divideFloor(left)
        : Money.zero,
    aheadOfPace: used - expected,
    progressBp: bp,
    elapsedBp: elapsed * 10000 ~/ days,
    state: state,
  );
}
