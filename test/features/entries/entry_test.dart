// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/container_repository_provider.dart';
import 'package:rasid/application/providers/entry_repository_provider.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/domain/engine/purchase_preview.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';
import 'package:rasid/features/entries/entry_controller.dart';
import 'package:rasid/shared/presentation/widgets/amount_keypad.dart';

import '../../fixtures/test_container.dart';

void main() {
  test('budget warns exactly at threshold and allows spending over limit', () {
    const budget = (
      icon: 'wallet',
      color: '#123456',
      name: 'Food',
      limit: Money.piastres(10000),
      used: Money.piastres(7000),
      alert: 8000,
    );
    expect(previewPurchase(budget, const Money.piastres(999)).alert, isFalse);
    expect(previewPurchase(budget, const Money.piastres(1000)).alert, isTrue);
    expect(previewPurchase(budget, const Money.piastres(3000)).over, isFalse);
    final over = previewPurchase(budget, const Money.piastres(3001));
    expect(over.over, isTrue);
    expect(over.after, const Money.piastres(-1));
  });

  testWidgets(
    'keypad rejects a second decimal, excess fractional digits and clears on hold',
    (tester) async {
      var money = Money.zero;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: AmountKeypad(onChanged: (value) => money = value),
          ),
        ),
      );
      for (final digit in '85..126'.split('')) {
        await tester.tap(find.byKey(ValueKey('keypad-$digit')));
        await tester.pumpAndSettle();
      }
      expect(money, const Money.piastres(8512));
      await expectLater(
        find.byType(AmountKeypad),
        matchesGoldenFile('goldens/keypad.png'),
      );
      await tester.longPress(find.byKey(const ValueKey('keypad-back')));
      await tester.pumpAndSettle();
      expect(money, Money.zero);
    },
  );
  test('controller preserves sign, blocks duplicates, reports available balance and saves income', () async {
    final c = testContainer();
    addTearDown(c.dispose);
    c.listen(entrySaveProvider, (_, _) {});
    final saver = c.read(entrySaveProvider.notifier);
    final repo = c.read(containerRepositoryProvider);
    final wallet = (await repo.create(
      const ContainerDetails(
        name: 'Wallet',
        icon: 'wallet',
        color: '#123456',
        type: ContainerType.cash,
      ),
      const Money.piastres(12000),
    ) as Success<MoneyContainer>).value;
    final draft = EntryDraft(
      containerId: wallet.id,
      amount: const Money.piastres(8500),
      title: 'Food',
      occurredAt: DateTime.utc(2030),
    );
    final pending = saver.save(draft, income: false);
    expect(await saver.save(draft, income: false), isA<ConflictFailure>());
    expect(await pending, isNull);
    expect(
      (await c
              .read(entryRepositoryProvider)
              .watchContainerPage(wallet.id)
              .first)
          .first
          .entry
          .amount,
      const Money.piastres(-8500),
    );
    expect(
      (await saver.save(
        draft,
        income: false,
      ) as InsufficientFundsFailure).available,
      const Money.piastres(3500),
    );
    expect(await saver.save(draft, income: true), isNull);
    expect(
      (await repo.watchOne(wallet.id).first)!.balance,
      const Money.piastres(12000),
    );
  });
}
