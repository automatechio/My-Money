import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/formatting/money_formatter.dart';
import 'package:rasid/core/money/basis_points.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';

void main() {
  const max = Money.piastres(9223372036854775807);
  const min = Money.piastres(-9223372036854775807 - 1);

  for (final (input, expected) in [
    ('125', 12500),
    ('125.5', 12550),
    ('125.50', 12550),
    ('125,50', 12550),
    (' 0000.01 ', 1),
    ('0', 0),
    ('92233720368547758.07', max.value),
  ]) {
    test('parses "$input" exactly', () {
      expect(
        (Money.parse(input) as Success<Money>).value,
        Money.piastres(expected),
      );
    });
  }
  for (final input in [
    '1e5',
    '12.345',
    'abc',
    '',
    '-85',
    '1,234.00',
    '1 234',
    '1.',
    'NaN',
    '92233720368547758.08',
    '123456789012345678',
  ]) {
    test('rejects "$input" with a validation failure', () {
      expect(
        (Money.parse(input) as FailureResult<Money>).failure,
        isA<ValidationFailure>(),
      );
    });
  }
  test('signed parser accepts minimum and rejects one below', () {
    expect(
      (Money.parse(
        '-92233720368547758.08',
        allowNegative: true,
      ) as Success<Money>).value,
      min,
    );
    expect(
      Money.parse('-92233720368547758.09', allowNegative: true),
      isA<FailureResult<Money>>(),
    );
  });
  test('value arithmetic, ordering and magnitude', () {
    const income = Money.piastres(100);
    const fee = Money.piastres(30);
    expect(income + -fee, income - fee);
    expect((-fee).abs(), fee);
    expect(fee.abs(), fee);
    expect((-fee).isNegative, isTrue);
    expect((income - income).isZero, isTrue);
    expect(income.compareTo(fee), greaterThan(0));
    expect({fee}.contains(const Money.piastres(30)), isTrue);
    expect(fee == Object(), isFalse);
  });
  test('arithmetic rejects results outside the native storage range', () {
    const unit = Money.piastres(1);
    expect(() => max + unit, throwsRangeError);
    expect(() => min - unit, throwsRangeError);
    expect(() => -min, throwsRangeError);
    expect(max - max, Money.zero);
  });
  test('division floors both signs', () {
    expect(const Money.piastres(11).divideFloor(2), const Money.piastres(5));
    expect(const Money.piastres(-11).divideFloor(2), const Money.piastres(-6));
    expect(min.divideFloor(1), min);
    expect(() => max.divideFloor(0), throwsArgumentError);
  });
  test('basis point allocation floors without intermediate overflow', () {
    expect(
      BasisPoints(2500).applyTo(const Money.piastres(2000000)),
      const Money.piastres(500000),
    );
    expect(
      BasisPoints(3333).applyTo(const Money.piastres(100)),
      const Money.piastres(33),
    );
    expect(
      BasisPoints(3333).applyTo(const Money.piastres(-100)),
      const Money.piastres(-34),
    );
    expect(BasisPoints(10000).applyTo(max), max);
    expect(BasisPoints(10000).applyTo(min), min);
    expect(() => BasisPoints(10001).applyTo(max), throwsRangeError);
    expect(() => BasisPoints(-1), throwsArgumentError);
    expect({BasisPoints(2500)}.contains(BasisPoints(2500)), isTrue);
  });
  test('formats exact integer values with locale separators and privacy', () {
    final formatter = MoneyFormatter();
    expect(formatter.format(const Money.piastres(12550)), '125.50 EGP');
    expect(formatter.format(const Money.piastres(-8500)), '-85.00 EGP');
    expect(formatter.format(const Money.piastres(-1)), '-0.01 EGP');
    expect(formatter.format(min), '-92,233,720,368,547,758.08 EGP');
    expect(formatter.format(max), '92,233,720,368,547,758.07 EGP');
    expect(formatter.format(min, obscured: true), '•••••• EGP');
    expect(
      MoneyFormatter(locale: 'de').format(const Money.piastres(125050)),
      '1.250,50 EGP',
    );
  });
}
