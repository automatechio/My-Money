// Worked examples for the proposed rules. No database or app writes.
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/domain/engine/distribution_engine.dart';
import 'package:rasid/domain/enums/database_enums.dart';

DistributionResult split(int income, {int targeted = 0}) => (distributeIncome(
  income: Money.piastres(income),
  directIncome: {if (targeted > 0) 'giving': Money.piastres(targeted)},
  rules: const [
    DistributionRule(
      branchId: 'essentials',
      mode: LimitMode.fixed,
      value: 200000,
    ),
    DistributionRule(branchId: 'giving', mode: LimitMode.percent, value: 500),
    DistributionRule(branchId: 'bills', mode: LimitMode.fixed, value: 60000),
    DistributionRule(
      branchId: 'reserve',
      mode: LimitMode.remainder,
      value: null,
    ),
  ],
) as Success<DistributionResult>).value;

int proportional(int rest, int oldBase, int newBase) {
  if (oldBase <= 0) throw ArgumentError.value(oldBase);
  return (BigInt.from(rest) * BigInt.from(newBase) ~/ BigInt.from(oldBase))
      .toInt();
}

void main() {
  test('early paycheck belongs to exactly one budget, targeted income stays separate', () {
    final deposits = [
      (posted: 12, period: 1, value: 800000),
      (posted: 1, period: 1, value: 20000),
    ];
    int sumWhere(
      bool Function(({int posted, int period, int value}) e) filter,
    ) => deposits.where(filter).fold(0, (n, e) => n + e.value);
    expect(sumWhere((e) => e.posted == 12), 800000);
    expect(sumWhere((e) => e.period == 12), 0);
    final january = split(deposits.first.value, targeted: deposits.last.value);
    expect(january.assigned.value, sumWhere((e) => e.period == 1));
    expect(january.limits['giving']!.value, 60000);
    expect(january.limits['reserve']!.value, 500000);
  });
  test('cover 100 from savings, spend 500 once and settle part of a bill', () {
    final plan = split(800000);
    final balances = plan.limits.map((k, v) => MapEntry(k, v.value));
    int total() => balances.values.fold(0, (a, b) => a + b);
    void cover(String from, String to, int amount) {
      if (amount <= 0 || amount > balances[from]! || from == to) {
        throw StateError('Invalid coverage');
      }
      balances[from] = balances[from]! - amount;
      balances[to] = balances[to]! + amount;
    }

    expect(() => cover('bills', 'giving', 60001), throwsStateError);
    expect(total(), 800000);
    cover('reserve', 'giving', 10000);
    expect(total(), 800000);
    balances['giving'] = balances['giving']! - 50000;
    expect(balances['giving'], 0);
    expect(balances['reserve']! * 10000 ~/ plan.limits['reserve']!.value, 9800);
    final due = {'internet': 35000, 'phone': 15000, 'service': 10000};
    const payment = 10000;
    due['internet'] = due['internet']! - payment;
    balances['bills'] = balances['bills']! - payment;
    expect(due['internet'], 25000);
    expect(balances['bills'], due.values.reduce((a, b) => a + b));
    expect(total(), 740000);
    expect(total() - balances['reserve']!, 250000);
  });
  test('carry alternatives preserve distinct funding and round only once', () {
    final rest = split(800000).limits['giving']!.value - 25000;
    final next = split(1000000);
    final goal = next.limits['giving']!.value;
    expect(goal, 50000);
    expect(goal + rest, 65000);
    expect(next.assigned.value + rest, 1015000);
    expect(next.limits['reserve']!.value - rest, 675000);
    expect(goal + proportional(rest, 800000, 1000000), 68750);
    expect(proportional(rest, 10000, 5000), 7500);
    expect(proportional(1, 3, 5), 1);
    expect(() => proportional(rest, 0, 1000000), throwsArgumentError);
  });
}
