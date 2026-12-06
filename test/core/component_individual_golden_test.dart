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
  final widgets = <String, WidgetBuilder>{
    'button': (context) => AppButton(label: 'Save', onPressed: () {}),
    'icon_button': (context) =>
        AppIconButton(icon: Icons.close, label: 'Close', onPressed: () {}),
    'card': (context) => const AppCard(child: Text('Card')),
    'money': (context) => const MoneyText(money: Money.piastres(125050)),
    'animated_money': (context) =>
        const AnimatedMoneyText(money: Money.piastres(-8500)),
    'text_field': (context) =>
        const AppTextField(label: 'Amount', error: 'Invalid amount'),
    'section': (context) => const SectionHeader(title: 'Activity'),
    'pill': (context) => StatePill(
      label: 'On track',
      icon: Icons.check,
      color: Theme.of(context).colorScheme.primary,
    ),
    'toggle': (context) => SegmentedToggle<int>(
      options: const {1: 'One', 2: 'Two'},
      value: 1,
      onChanged: (_) {},
    ),
    'sheet': (context) =>
        const AppSheet(title: 'Sheet', closeLabel: 'Close', body: Text('Body')),
    'dialog': (context) =>
        const AppDialog(title: 'Confirm', body: Text('Body'), actions: []),
    'empty': (context) => EmptyState(
      title: 'Empty',
      message: 'Add one',
      actionLabel: 'Add',
      onAction: () {},
    ),
    'error': (context) =>
        ErrorState(message: 'Error', retryLabel: 'Retry', onRetry: () {}),
    'skeleton': (context) => const LoadingSkeleton(shape: SkeletonShape.card),
    'filters': (context) => AppFilterChips<int>(
      options: const {1: 'Income', 2: 'Expense'},
      selected: const {1},
      onChanged: (_, _) {},
    ),
    'scaffold': (context) =>
        const AppScaffold(title: 'Page', children: [Text('Content')]),
  };
  for (final (name, theme) in [
    ('dark', AppTheme.dark),
    ('light', AppTheme.light),
    ('gold', AppTheme.midnightGold),
  ]) {
    for (final entry in widgets.entries) {
      testWidgets('${entry.key} $name', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(child: entry.value(context)),
              ),
            ),
          ),
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/${entry.key}_$name.png'),
        );
      });
    }
  }
}
