import 'dart:convert';

import 'package:rasid/core/money/money.dart';
import 'package:rasid/domain/engine/installment.dart';

enum CarryMode { archive, funded, obligation, fraction, proportional }

/// An allocation decision belongs to a single source branch and period.
class Carry {
  const Carry(
    this.source,
    this.branch,
    this.mode,
    this.remaining,
    this.basis,
    this.bp,
    this.dues,
  );
  final String source, branch;
  final CarryMode mode;
  final Money remaining, basis;
  final int bp;
  final List<Installment> dues;
  Money amount(Money income) {
    if (mode == CarryMode.archive) return Money.zero;
    if (remaining.value <= 0 ||
        bp < 1 ||
        bp > 10000 ||
        mode == CarryMode.proportional && basis.value <= 0) {
      throw const FormatException();
    }
    final (n, d) = switch (mode) {
      CarryMode.proportional => (income.value, basis.value),
      CarryMode.fraction => (bp, 10000),
      _ => (1, 1),
    };
    return Money.fromExactPiastres(
      BigInt.from(remaining.value) * BigInt.from(n) ~/ BigInt.from(d),
    );
  }

  Money obligation(Money income) =>
      mode == CarryMode.funded ? Money.zero : amount(income);
  // The carried amount already includes arrears. Never add them again.
  List<Installment> arrears(Money income) {
    var left = amount(income);
    final result = <Installment>[];
    for (final i in dues) {
      if (left.isZero) break;
      final allocated = left.compareTo(i.amount) < 0 ? left : i.amount;
      result.add(
        Installment(
          id: i.id,
          name: i.name,
          amount: allocated,
          anchor: i.anchor,
          overrideDate: i.anchor,
          every: 0,
          remind: i.remind,
        ),
      );
      left -= allocated;
    }
    return result;
  }

  String encode() => jsonEncode({
    'source': source,
    'branch': branch,
    'mode': mode.name,
    'remaining': remaining.value,
    'basis': basis.value,
    'bp': bp,
    'dues': Installment.encode(dues),
  });
  static Carry? decode(String? raw) {
    if (raw == null) return null;
    final j = jsonDecode(raw) as Map<String, Object?>;
    final c = Carry(
      j['source']! as String,
      j['branch']! as String,
      CarryMode.values.byName(j['mode']! as String),
      Money.piastres(j['remaining']! as int),
      Money.piastres(j['basis']! as int),
      j['bp']! as int,
      Installment.decode(j['dues']! as String),
    );
    c.amount(Money.zero);
    return c;
  }
}
