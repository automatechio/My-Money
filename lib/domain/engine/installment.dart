import 'dart:convert';

import 'package:rasid/core/money/money.dart';

String dateKey(DateTime d) => d.toIso8601String().substring(0, 10);

/// A zero interval is one-time. Exceptions belong only to this snapshot.
class Installment {
  const Installment({
    required this.id,
    required this.name,
    required this.amount,
    required this.anchor,
    required this.every,
    this.remind = false,
    this.skip = false,
    this.overrideDate,
  });
  final String id, name;
  final Money amount;
  final DateTime anchor;
  final DateTime? overrideDate;
  final int every;
  final bool remind, skip;
  DateTime? due(DateTime start, DateTime end) {
    if (overrideDate != null) return overrideDate;
    for (
      var cursor = DateTime(start.year, start.month);
      !cursor.isAfter(end);
      cursor = DateTime(cursor.year, cursor.month + 1)
    ) {
      final n = (cursor.year - anchor.year) * 12 + cursor.month - anchor.month;
      if (n < 0 || (every == 0 ? n != 0 : n % every != 0)) continue;
      final d = DateTime(
        cursor.year,
        cursor.month,
        anchor.day.clamp(1, DateTime(cursor.year, cursor.month + 1, 0).day),
      );
      if (!d.isBefore(start) && !d.isAfter(end)) return d;
    }
    return null;
  }

  Map<String, Object?> json({bool fresh = false}) => {
    'id': id,
    'name': name,
    'amount': amount.value,
    'first': dateKey(anchor),
    'every': every,
    'remind': remind,
    if (!fresh && skip) 'skip': true,
    if (!fresh && overrideDate != null) 'override': dateKey(overrideDate!),
  };
  static String encode(Iterable<Installment> rows, {bool fresh = false}) =>
      jsonEncode(rows.map((r) => r.json(fresh: fresh)).toList());
  static List<Installment> decode(String raw) {
    final ids = <String>{};
    return (jsonDecode(raw) as List).cast<Map<String, Object?>>().map((m) {
      final i = Installment(
        id: m['id']! as String,
        name: m['name']! as String,
        amount: Money.piastres(m['amount']! as int),
        anchor: DateTime.parse(m['first']! as String),
        every: m['every']! as int,
        remind: m['remind'] as bool? ?? false,
        skip: m['skip'] as bool? ?? false,
        overrideDate: m['override'] == null
            ? null
            : DateTime.parse(m['override']! as String),
      );
      if (!ids.add(i.id) ||
          i.id.isEmpty ||
          i.name.trim().isEmpty ||
          i.amount.value <= 0 ||
          i.every < 0 ||
          i.every > 120 ||
          dateKey(i.anchor) != m['first']) {
        throw const FormatException();
      }
      return i;
    }).toList();
  }
}

Money dueTotal(List<Installment> items, DateTime start, DateTime end) => items
    .where((i) => !i.skip && i.due(start, end) != null)
    .fold(Money.zero, (n, i) => n + i.amount);

Money sumMoney(Iterable<Money> values) =>
    values.fold(Money.zero, (n, v) => n + v);
Map<String, Money> decodeCoverage(String raw) =>
    (jsonDecode(raw) as Map<String, Object?>).map(
      (k, v) => MapEntry(k, Money.piastres(v! as int)),
    );
String encodeCoverage(Map<String, Money> values) =>
    jsonEncode(values.map((k, v) => MapEntry(k, v.value)));

class BudgetSlot {
  BudgetSlot(this.id, this.name, this.base, this.items);
  final String id, name;
  final Money base;
  final List<Installment> items;
  final paid = <String, Money>{}, extra = <String, Money>{};
  bool saving = false, pending = false;
  Money? savedCap;
  Money get saved => savedCap ?? remaining;
  Money carry = Money.zero;
  Money used = Money.zero, incoming = Money.zero, outgoing = Money.zero;
  Money get limit => base + incoming - outgoing;
  Money get remaining => limit - used;
  Money target(Installment item) =>
      item.amount + (extra[item.id] ?? Money.zero);
  Money outstanding(Installment item) =>
      target(item) - (paid[item.id] ?? Money.zero);
  Money get free => remaining - sumMoney(items.map(outstanding));
}

class BudgetViolation implements Exception {
  const BudgetViolation();
}

class BudgetBook {
  BudgetBook(this.slots, this.unassigned, {this.advisory = false});
  final bool advisory;
  final Map<String, BudgetSlot> slots;
  Money unassigned;
  String get revision => jsonEncode([
    unassigned.value,
    for (final r in slots.values)
      [
        r.id,
        r.name,
        r.base.value,
        r.used.value,
        r.incoming.value,
        r.outgoing.value,
        for (final i in r.items) [i.json(), r.outstanding(i).value],
      ],
  ]);
  void post({
    Money increase = Money.zero,
    required String target,
    required Money amount,
    required Map<String, Money> donors,
    String? item,
  }) {
    final row = slots[target];
    if (row == null ||
        amount.value <= 0 ||
        sumMoney(donors.values).compareTo(amount) > 0) {
      throw const BudgetViolation();
    }
    if (increase.isNegative ||
        increase.compareTo(amount) >= 0 ||
        item == null && !increase.isZero) {
      throw const BudgetViolation();
    }
    if (item != null) {
      row.extra[item] = (row.extra[item] ?? Money.zero) + increase;
      if (!row.items.any((i) => i.id == item)) throw const BudgetViolation();
      row.paid[item] = (row.paid[item] ?? Money.zero) + amount;
    }
    for (final d in donors.entries) {
      if (d.key == target || d.value.value <= 0) throw const BudgetViolation();
      if (d.key.isEmpty) {
        unassigned -= d.value;
      } else {
        final source = slots[d.key];
        if (source == null) throw const BudgetViolation();
        source.outgoing += d.value;
      }
      row.incoming += d.value;
    }
    row.used += amount;
  }

  void check() {
    if ((!advisory && unassigned.isNegative) ||
        slots.values.any(
          (r) =>
              (!advisory && r.free.isNegative) ||
              r.items.any((i) => r.outstanding(i).isNegative),
        )) {
      throw const BudgetViolation();
    }
  }

  void approve(
    String target,
    Money amount,
    Map<String, Money> donors,
    String? item, {
    Money increase = Money.zero,
  }) {
    final row = slots[target];
    if (row == null) throw const BudgetViolation();
    final available = item == null
        ? row.free
        : row.outstanding(
            row.items.where((i) => i.id == item).firstOrNull ??
                (throw const BudgetViolation()),
          );
    final difference = amount - available;
    if (item != null && available.isZero ||
        increase !=
            (item != null && difference.value > 0 ? difference : Money.zero)) {
      throw const BudgetViolation();
    }
    final gap = item == null ? difference : increase - row.free;
    if (advisory && donors.isNotEmpty) {
      for (final donor in donors.entries) {
        final available = donor.key.isEmpty
            ? unassigned
            : slots[donor.key]?.free;
        if (available == null || donor.value.compareTo(available) > 0) {
          throw const BudgetViolation();
        }
      }
    }
    if ((!advisory || donors.isNotEmpty) &&
        sumMoney(donors.values) != (gap.isNegative ? Money.zero : gap)) {
      throw const BudgetViolation();
    }
    post(
      increase: increase,
      target: target,
      amount: amount,
      donors: donors,
      item: item,
    );
    check();
  }
}
