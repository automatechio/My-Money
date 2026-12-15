// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/shared/presentation/widgets/budget_charts.dart';

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
    ('gold', AppTheme.midnightGold),
    ('rtl', AppTheme.dark),
  ]) {
    testWidgets('budget ranges and slice selection $name', (tester) async {
      int? selected;
      final rtl = name == 'rtl';
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: Column(
                children: [
                  for (final n in [0, 50, 85, 100, 130])
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: ProgressBarWithPace(
                        progressBp: n * 100,
                        elapsedBp: 6000,
                        label: '$n%',
                      ),
                    ),
                  BudgetDonut(
                    weights: const [1, 3],
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.error,
                    ],
                    label: 'Budget',
                    onTap: (i) => selected = i,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('130%'), findsOneWidget);
      await tester.tapAt(
        tester.getCenter(find.byType(BudgetDonut)) +
            Offset(rtl ? -50 : 50, -50),
      );
      expect(selected, 0);
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/budget_$name.png'),
      );
    });
  }
}
