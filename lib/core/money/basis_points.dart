import 'package:rasid/core/money/money.dart';

/// 10,000 units are 100%. Progress may exceed 100%.
final class BasisPoints {
  BasisPoints(this.value) {
    if (value < 0) throw ArgumentError.value(value, 'value');
  }

  final int value;
  static final _scale = BigInt.from(10000);

  Money applyTo(Money money) {
    final product = BigInt.from(money.value) * BigInt.from(value);
    // Remove the nonnegative remainder for floor division on either sign.
    return Money.fromExactPiastres((product - product % _scale) ~/ _scale);
  }

  @override
  bool operator ==(Object other) =>
      other is BasisPoints && value == other.value;
  @override
  int get hashCode => value.hashCode;
}
