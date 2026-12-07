import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/domain/engine/running_balance_calculator.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';

void main() {
  LedgerEntry entry(
    String id,
    int amount,
    DateTime date, {
    bool deleted = false,
    String containerId = 'c',
  }) => LedgerEntry(
    id: id,
    containerId: containerId,
    kind: EntryKind.income,
    amount: Money.piastres(amount),
    title: 'Entry',
    occurredAt: date,
    createdAt: date,
    updatedAt: date,
    deletedAt: deleted ? date : null,
  );
  test(
    'sorts by date and ID, skips deleted entries and preserves the input order',
    () {
      final now = DateTime.utc(2026, 12, 7);
      final rows = [
        entry('b', -40, now),
        entry('c', 500, now, deleted: true),
        entry('a', 100, now),
        entry('older', 20, now.subtract(const Duration(days: 1))),
      ];
      final balances = calculateRunningBalances(rows);
      expect(balances.map((id, value) => MapEntry(id, value.value)), {
        'older': 20,
        'a': 120,
        'b': 80,
      });
      expect(rows.first.id, 'b');
    },
  );
  test(
    'rejects duplicate IDs and balances outside the signed 64-bit range',
    () {
      final now = DateTime.utc(2026, 12, 7);
      expect(
        () =>
            calculateRunningBalances([entry('a', 1, now), entry('a', 1, now)]),
        throwsArgumentError,
      );
      expect(
        () => calculateRunningBalances([
          entry('a', 9223372036854775807, now),
          entry('b', 1, now),
        ]),
        throwsRangeError,
      );
    },
  );
  test('keeps separate running balances for different containers', () {
    final now = DateTime.utc(2026, 12, 7);
    final balances = calculateRunningBalances([
      entry('a', 100, now),
      entry('b', 200, now, containerId: 'other'),
      entry('c', -40, now),
    ]);
    expect(balances.map((id, value) => MapEntry(id, value.value)), {
      'a': 100,
      'b': 200,
      'c': 60,
    });
  });
}
