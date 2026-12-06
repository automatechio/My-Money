// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

void main() {
  for (final (name, theme) in [
    ('dark', AppTheme.dark),
    ('light', AppTheme.light),
    ('gold', AppTheme.midnightGold),
  ]) {
    testWidgets('component snapshot $name', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppButton(label: 'Disabled', onPressed: null),
                  AppButton(label: 'Continue', onPressed: () {}),
                  const AppTextField(label: 'Amount', error: 'Invalid amount'),
                  const AppCard(
                    child: MoneyText(money: Money.piastres(125050)),
                  ),
                  const LoadingSkeleton(shape: SkeletonShape.row),
                ],
              ),
            ),
          ),
        ),
      );
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/components_$name.png'),
      );
    });
  }
}
