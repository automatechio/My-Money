import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/ids/id_generator.dart';
import 'package:rasid/core/money/money.dart';

import '../fixtures/fake_id_generator.dart';

void main() {
  test('fixed clock exposes one instant in UTC and local time', () {
    final instant = DateTime.utc(2026, 12, 6, 23, 59);
    final clock = FixedAppClock(instant);
    expect(clock.nowUtc(), instant);
    expect(clock.nowLocal().isUtc, isFalse);
    expect(clock.nowLocal().toUtc(), instant);
  });
  test('production IDs have UUID v4 version and variant', () {
    const generator = UuidIdGenerator();
    final first = generator.next();
    expect(
      first,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(generator.next(), isNot(first));
  });
  test('fixture IDs are predictable and exhaustion is explicit', () {
    final ids = FakeIdGenerator(['a', 'b']);
    expect(ids.next(), 'a');
    expect(ids.next(), 'b');
    expect(ids.next, throwsStateError);
  });
  test('insufficient funds retains values for localized messages', () {
    const failure = InsufficientFundsFailure(
      containerName: 'Wallet',
      available: Money.piastres(100),
      requiredAmount: Money.piastres(200),
    );
    expect(failure.containerName, 'Wallet');
    expect(failure.available, const Money.piastres(100));
    expect(failure.requiredAmount, const Money.piastres(200));
  });
}
