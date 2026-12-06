// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';
import 'package:rasid/shared/presentation/widgets/app_overlays.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

void main() {
  testWidgets('card and feedback actions invoke their callbacks', (
    tester,
  ) async {
    var actions = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Column(
            children: [
              AppCard(onTap: () => actions++, child: const Text('Card')),
              EmptyState(
                title: 'Empty',
                message: 'Add one',
                actionLabel: 'Add',
                onAction: () => actions++,
              ),
              ErrorState(
                message: 'Error',
                retryLabel: 'Retry',
                onRetry: () => actions++,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Card'));
    await tester.pump();
    await tester.tap(find.text('Add'));
    await tester.pump();
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(actions, 3);
  });
  testWidgets('filter toggles its selected state', (tester) async {
    var selected = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AppFilterChips<int>(
              options: const {1: 'Food'},
              selected: selected ? {1} : <int>{},
              onChanged: (_, value) => setState(() => selected = value),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Food'));
    await tester.pump();
    expect(selected, isTrue);
    expect(tester.widget<FilterChip>(find.byType(FilterChip)).selected, isTrue);
    await tester.tap(find.text('Food'));
    await tester.pump();
    expect(selected, isFalse);
  });
  testWidgets('sheet close and dialog actions dismiss their routes', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                TextButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => const AppSheet(
                      title: 'Sheet',
                      closeLabel: 'Close sheet',
                      body: Text('Content'),
                    ),
                  ),
                  child: const Text('Open sheet'),
                ),
                TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (context) => AppDialog(
                      title: 'Dialog',
                      body: const Text('Body'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Confirm'),
                        ),
                      ],
                    ),
                  ),
                  child: const Text('Open dialog'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Sheet'), findsOneWidget);
    await tester.tap(find.byTooltip('Close sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Sheet'), findsNothing);
    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('Dialog'), findsNothing);
  });
  testWidgets('animated amount updates semantics and privacy', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: AnimatedMoneyText(money: Money.piastres(100)),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(AnimatedMoneyText)).label,
      '1.00 EGP',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: AnimatedMoneyText(money: Money.piastres(250)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester.getSemantics(find.byType(AnimatedMoneyText)).label,
      '2.50 EGP',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: AnimatedMoneyText(money: Money.piastres(250), obscured: true),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(AnimatedMoneyText)).label,
      '•••••• EGP',
    );
    semantics.dispose();
  });
}
