import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/features/plans/branch_editor_logic.dart';

void main() {
  test('25 percent at 20,000 converts exactly in both directions', () {
    const income = Money.piastres(2000000);
    final fixed = convertLimit(2500, LimitMode.fixed, income)!;
    expect(fieldAmount(fixed), '5000.00');
    expect(convertLimit(fixed, LimitMode.percent, income), 2500);
    expect(convertLimit(1, LimitMode.percent, Money.zero), isNull);
    expect(convertLimit(1, LimitMode.fixed, const Money.piastres(19999)), 1);
  });
}
