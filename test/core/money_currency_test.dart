// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

void main() {
  testWidgets('plain and animated amounts use their own currency', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: Column(
            children: [
              MoneyText(money: Money.piastres(1250), currencyCode: 'USD'),
              MoneyText(money: Money.piastres(250)),
              AnimatedMoneyText(
                money: Money.piastres(100),
                currencyCode: 'EUR',
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('12.50 USD'), findsOneWidget);
    expect(find.text('2.50 EGP'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(AnimatedMoneyText)).label,
      '1.00 EUR',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: AnimatedMoneyText(
            money: Money.piastres(150),
            currencyCode: 'USD',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester.getSemantics(find.byType(AnimatedMoneyText)).label,
      '1.50 USD',
    );
    semantics.dispose();
  });
}
