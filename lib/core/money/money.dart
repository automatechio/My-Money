import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/result/result.dart';

/// A signed SQLite INTEGER in piastres. Overflow is rejected before narrowing.
final class Money implements Comparable<Money> {
  const Money.piastres(this.value);

  static const zero = Money.piastres(0);
  static final _input = RegExp(r'^(-?)0*([0-9]{1,17})(?:[.,]([0-9]{1,2}))?$');

  final int value;

  factory Money.fromExactPiastres(BigInt piastres) {
    if (!piastres.isValidInt) {
      throw RangeError('Amount exceeds the signed 64-bit piastre range.');
    }
    return Money.piastres(piastres.toInt());
  }

  /// Forms accept unsigned input unless a signed value is explicitly permitted.
  static Result<Money> parse(String input, {bool allowNegative = false}) {
    final match = _input.firstMatch(input.trim());
    if (match == null || (!allowNegative && match[1] == '-')) {
      return const FailureResult(ValidationFailure());
    }
    final digits = '${match[1]}${match[2]}${(match[3] ?? '').padRight(2, '0')}';
    final piastres = int.tryParse(digits, radix: 10);
    if (piastres == null) return const FailureResult(ValidationFailure());
    return Success(Money.piastres(piastres));
  }

  bool get isZero => value == 0;
  bool get isNegative => value < 0;
  Money abs() => isNegative ? -this : this;

  Money operator +(Money other) =>
      Money.fromExactPiastres(BigInt.from(value) + BigInt.from(other.value));
  Money operator -(Money other) =>
      Money.fromExactPiastres(BigInt.from(value) - BigInt.from(other.value));
  Money operator -() => Money.fromExactPiastres(-BigInt.from(value));

  Money divideFloor(int divisor) {
    if (divisor <= 0) throw ArgumentError.value(divisor, 'divisor');
    final quotient = value ~/ divisor;
    return Money.piastres(
      isNegative && value % divisor != 0 ? quotient - 1 : quotient,
    );
  }

  @override
  int compareTo(Money other) => value.compareTo(other.value);
  @override
  bool operator ==(Object other) => other is Money && value == other.value;
  @override
  int get hashCode => value.hashCode;
}
