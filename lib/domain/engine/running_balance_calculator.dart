import 'package:rasid/core/money/money.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';

/// Derives each active entry's per-container running balance without mutating input.
Map<String, Money> calculateRunningBalances(Iterable<LedgerEntry> entries) {
  final ordered = entries.where((entry) => entry.deletedAt == null).toList()
    ..sort((a, b) {
      final timeOrder = a.occurredAt.compareTo(b.occurredAt);
      return timeOrder != 0 ? timeOrder : a.id.compareTo(b.id);
    });
  final totals = <String, BigInt>{};
  final result = <String, Money>{};
  for (final entry in ordered) {
    if (result.containsKey(entry.id)) throw ArgumentError('Duplicate entry ID');
    final total =
        (totals[entry.containerId] ?? BigInt.zero) +
        BigInt.from(entry.amount.value);
    totals[entry.containerId] = total;
    result[entry.id] = Money.fromExactPiastres(total);
  }
  return Map.unmodifiable(result);
}
