import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/domain/engine/branch_progress.dart';

void main() {
  test('period boundaries and calendar rollover', () {
    for (final (day, start, first, last) in [
      (12, 1, DateTime(2026, 12), DateTime(2026, 12, 31)),
      (12, 25, DateTime(2026, 11, 25), DateTime(2026, 12, 24)),
      (28, 25, DateTime(2026, 12, 25), DateTime(2027, 1, 24)),
    ]) {
      expect(PlanPeriodCalculator.calculate(DateTime(2026, 12, day), start), (
        start: first,
        end: last,
      ));
    }
    expect(
      PlanPeriodCalculator.calculate(DateTime(2024, 2), 1).end,
      DateTime(2024, 2, 29),
    );
    expect(
      () => PlanPeriodCalculator.calculate(DateTime(2024), 29),
      throwsRangeError,
    );
  });
  BranchProgress progress(int used, {int day = 12, int limit = 500000}) =>
      branchProgress(
        limit: Money.piastres(limit),
        used: Money.piastres(used),
        start: DateTime(2026, 12),
        end: DateTime(2026, 12, 31),
        today: DateTime(2026, 12, day),
      );
  test('safe amount includes today and handles boundaries', () {
    final p = progress(320000);
    expect(p.progressBp, 6400);
    expect(p.elapsedBp, 3870);
    expect(p.safePerDay.value, 9000);
    expect(p.aheadOfPace.value, isPositive);
    expect(progress(0, day: 0).safePerDay.value, 500000 ~/ 31);
    expect(progress(0, day: 31).safePerDay.value, 500000);
    expect(progress(0, day: 32).safePerDay.value, 0);
    expect(progress(0, limit: 0).state, ProgressState.empty);
    expect(progress(1, limit: 0).state, ProgressState.over);
    for (final (amount, state) in [
      (349999, ProgressState.normal),
      (350000, ProgressState.attention),
      (400000, ProgressState.warning),
      (500000, ProgressState.warning),
      (500001, ProgressState.over),
    ]) {
      expect(progress(amount).state, state);
    }
  });
}
