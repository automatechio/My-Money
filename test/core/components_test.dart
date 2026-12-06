// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

class WideRadii extends AppRadii {
  const WideRadii();
  @override
  double get md => 32;
}

void main() {
  for (final (name, theme) in [
    ('dark', AppTheme.dark),
    ('light', AppTheme.light),
    ('gold', AppTheme.midnightGold),
  ]) {
    testWidgets('$name controls render and handle states', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Column(
              children: [
                AppButton(label: 'Go', onPressed: () => presses++),
                const AppButton(label: 'Disabled', onPressed: null),
                const AppButton(
                  label: 'Loading',
                  onPressed: null,
                  isLoading: true,
                ),
                AppIconButton(
                  icon: Icons.close,
                  label: 'Close sheet',
                  onPressed: () {},
                ),
                const AppTextField(label: 'Name', error: 'Required'),
                const MoneyText(money: Money.piastres(-8500)),
                const MoneyText(money: Money.piastres(100), obscured: true),
                const LoadingSkeleton(shape: SkeletonShape.row),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Go'));
      await tester.tap(find.text('Disabled'));
      expect(presses, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byTooltip('Close sheet'), findsOneWidget);
      expect(find.text('Required'), findsOneWidget);
      expect(find.text('-85.00 EGP'), findsOneWidget);
      expect(find.text('•••••• EGP'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('hiding an animated amount removes the old value immediately', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: AnimatedMoneyText(money: Money.piastres(125050)),
        ),
      ),
    );
    expect(find.bySemanticsLabel('1,250.50 EGP'), findsOneWidget);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: AnimatedMoneyText(
            money: Money.piastres(125050),
            obscured: true,
          ),
        ),
      ),
    );
    expect(find.text('1,250.50 EGP'), findsNothing);
    expect(find.text('•••••• EGP'), findsOneWidget);
  });
  testWidgets('card uses the shared radius token', (tester) async {
    final original = AppTheme.dark.extension<AppTokens>()!;
    final theme = AppTheme.dark.copyWith(
      extensions: [original.copyWith(radius: const WideRadii())],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(body: AppCard(child: Text('Card'))),
      ),
    );
    final decoration =
        tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.byType(AppCard),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;
    expect(decoration.borderRadius, BorderRadius.circular(32));
  });
  testWidgets('icon action exposes its label to accessibility services', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: AppIconButton(
            icon: Icons.close,
            label: 'Close sheet',
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(AppIconButton)),
      matchesSemantics(
        label: 'Close sheet',
        isButton: true,
        hasTapAction: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
    semantics.dispose();
  });
}
