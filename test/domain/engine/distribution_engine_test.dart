import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/domain/engine/distribution_engine.dart';
import 'package:rasid/domain/enums/database_enums.dart';

void main() {
  test(
    'advisory keeps fixed targets and resumes variables on cumulative income',
    () {
      DistributionResult split(int amount) => (distributeIncome(
        advisory: true,
        income: Money.piastres(amount),
        rules: const [
          DistributionRule(
            branchId: 'fixed',
            mode: LimitMode.fixed,
            value: 200000,
          ),
          DistributionRule(
            branchId: 'gift',
            mode: LimitMode.percent,
            value: 500,
          ),
          DistributionRule(
            branchId: 'rest',
            mode: LimitMode.remainder,
            value: null,
          ),
        ],
      ) as Success<DistributionResult>).value;
      final low = split(100000);
      expect(low.shortfall.value, 105000);
      expect(low.limits.values.map((m) => m.value), [200000, 0, 0]);
      expect(low.assigned + low.unassigned, const Money.piastres(100000));
      final next = split(800001);
      expect(next.shortfall, Money.zero);
      expect(next.limits.values.map((m) => m.value), [200000, 40000, 560001]);
    },
  );
  const rules = [
    DistributionRule(branchId: 'rent', mode: LimitMode.fixed, value: 500000),
    DistributionRule(
      branchId: 'subscriptions',
      mode: LimitMode.fixed,
      value: 65000,
    ),
    DistributionRule(branchId: 'savings', mode: LimitMode.percent, value: 2000),
    DistributionRule(branchId: 'food', mode: LimitMode.percent, value: 2500),
    DistributionRule(
      branchId: 'transport',
      mode: LimitMode.percent,
      value: 1000,
    ),
    DistributionRule(branchId: 'fun', mode: LimitMode.remainder, value: null),
  ];
  test('golden 20000 EGP distribution', () {
    final result = (distributeIncome(
      income: const Money.piastres(2000000),
      rules: rules,
    ) as Success<DistributionResult>).value;
    expect(result.limits.map((k, v) => MapEntry(k, v.value)), {
      'rent': 500000,
      'subscriptions': 65000,
      'savings': 400000,
      'food': 500000,
      'transport': 200000,
      'fun': 335000,
    });
    expect(result.assigned.value, 2000000);
    expect(result.unassigned, Money.zero);
  });
  test('20001.37 EGP loses no piastres', () {
    final result = (distributeIncome(
      income: const Money.piastres(2000137),
      rules: rules,
    ) as Success<DistributionResult>).value;
    expect(
      result.limits.values.fold<int>(0, (sum, money) => sum + money.value),
      2000137,
    );
  });
  test('103.75 percent reports exact overage', () {
    // 2,000,000 × 10375 / 10000 - 2,000,000 = 75,000 piastres.
    final result = distributeIncome(
      income: const Money.piastres(2000000),
      rules: const [
        DistributionRule(branchId: 'a', mode: LimitMode.percent, value: 10000),
        DistributionRule(branchId: 'b', mode: LimitMode.percent, value: 375),
      ],
    ) as FailureResult<DistributionResult>;
    expect((result.failure as PlanOverAllocatedFailure).overage.value, 75000);
  });
  test('multiple remainders and invalid rules return typed failures', () {
    expect(
      (distributeIncome(
        income: Money.zero,
        rules: const [
          DistributionRule(
            branchId: 'a',
            mode: LimitMode.remainder,
            value: null,
          ),
          DistributionRule(
            branchId: 'b',
            mode: LimitMode.remainder,
            value: null,
          ),
        ],
      ) as FailureResult<DistributionResult>).failure,
      isA<MultipleRemainderBranchesFailure>(),
    );
    for (final input in [
      const DistributionRule(branchId: '', mode: LimitMode.fixed, value: 1),
      const DistributionRule(branchId: 'a', mode: LimitMode.fixed, value: -1),
      const DistributionRule(
        branchId: 'a',
        mode: LimitMode.remainder,
        value: 0,
      ),
      const DistributionRule(
        branchId: 'a',
        mode: LimitMode.percent,
        value: 10001,
      ),
    ]) {
      expect(
        (distributeIncome(
          income: Money.zero,
          rules: [input],
        ) as FailureResult<DistributionResult>).failure,
        isA<ValidationFailure>(),
      );
    }
    expect(
      distributeIncome(income: Money.zero, rules: [rules.first, rules.first]),
      isA<FailureResult<DistributionResult>>(),
    );
  });
  test('unassigned, zero income, and direct income', () {
    const branches = [
      DistributionRule(branchId: 'a', mode: LimitMode.percent, value: 2500),
      DistributionRule(branchId: 'b', mode: LimitMode.percent, value: 2500),
    ];
    final zero = (distributeIncome(
      income: Money.zero,
      rules: branches,
    ) as Success<DistributionResult>).value;
    expect(zero.assigned, Money.zero);
    final result = (distributeIncome(
      income: const Money.piastres(101),
      rules: branches,
      directIncome: const {'a': Money.piastres(20)},
    ) as Success<DistributionResult>).value;
    expect(result.limits['a']!.value, 45);
    expect(result.limits['b']!.value, 25);
    expect(result.unassigned.value, 51);
    expect(
      distributeIncome(
        income: Money.zero,
        rules: branches,
        directIncome: const {'missing': Money.piastres(1)},
      ),
      isA<FailureResult<DistributionResult>>(),
    );
  });
  test('seeded randomized allocations conserve every piastre', () {
    final rng = Random(27);
    for (var i = 0; i < 1000; i++) {
      final income = rng.nextInt(1000000000);
      final p = rng.nextInt(10001);
      final result = (distributeIncome(
        income: Money.piastres(income),
        rules: [
          DistributionRule(branchId: 'a', mode: LimitMode.percent, value: p),
          const DistributionRule(
            branchId: 'b',
            mode: LimitMode.remainder,
            value: null,
          ),
        ],
      ) as Success<DistributionResult>).value;
      expect(
        result.limits.values.fold<int>(0, (sum, m) => sum + m.value),
        income,
      );
    }
  });
  test('large intermediate products remain exact', () {
    const max = Money.piastres(9223372036854775807);
    final result = distributeIncome(
      income: max,
      rules: const [
        DistributionRule(
          branchId: 'all',
          mode: LimitMode.percent,
          value: 10000,
        ),
      ],
    ) as Success<DistributionResult>;
    expect(result.value.limits['all'], max);
    expect(result.value.unassigned, Money.zero);
  });
}
