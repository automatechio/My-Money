// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/core/icons/icon_palette.dart';
import 'package:rasid/core/icons/icon_registry.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/core/theme/theme_controller.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';
import 'package:rasid/shared/presentation/widgets/app_overlays.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';
import 'package:rasid/shared/presentation/widgets/budget_charts.dart';
import 'package:rasid/shared/presentation/widgets/icon_color_picker.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

/// Developer gallery for shared components and theme previews.
class AppGallery extends ConsumerStatefulWidget {
  const AppGallery({super.key});
  @override
  ConsumerState<AppGallery> createState() => _AppGalleryState();
}

class _AppGalleryState extends ConsumerState<AppGallery> {
  final Set<int> selected = {};
  bool alternateAmount = false;
  String selectedIcon = IconRegistry.fallbackKey;
  String selectedColor = IconPalette.options.first.hex;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    return AppScaffold(
      title: 'Component gallery',
      children: [
        SegmentedToggle<AppThemeMode>(
          options: const {
            AppThemeMode.dark: 'Dark',
            AppThemeMode.light: 'Light',
            AppThemeMode.midnightGold: 'Gold',
          },
          value:
              (ref.watch(themeControllerProvider).value ?? AppThemeMode.dark) ==
                  AppThemeMode.system
              ? AppThemeMode.dark
              : (ref.watch(themeControllerProvider).value ?? AppThemeMode.dark),
          onChanged: (mode) => unawaited(
            ref.read(themeControllerProvider.notifier).select(mode),
          ),
        ),
        SizedBox(height: t.space.md),
        const ProgressBarWithPace(
          progressBp: 8500,
          elapsedBp: 6000,
          label: '85%',
        ),
        BudgetDonut(
          weights: const [3, 1],
          colors: [t.color.accent, t.color.income],
          label: '75%',
        ),
        for (final variant in AppButtonVariant.values)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: t.space.sm),
            child: Wrap(
              spacing: t.space.sm,
              runSpacing: t.space.sm,
              children: [
                AppButton(
                  label: variant.name,
                  variant: variant,
                  onPressed: () {},
                ),
                AppButton(
                  label: '${variant.name} disabled',
                  variant: variant,
                  onPressed: null,
                ),
                AppButton(
                  label: '${variant.name} loading',
                  variant: variant,
                  onPressed: null,
                  isLoading: true,
                ),
                AppButton(
                  label: '${variant.name} success',
                  variant: variant,
                  onPressed: null,
                  isSuccess: true,
                ),
              ],
            ),
          ),
        const AppButton(label: 'Disabled', onPressed: null),
        const AppButton(label: 'Loading', onPressed: null, isLoading: true),
        const AppButton(label: 'Success', onPressed: null, isSuccess: true),
        for (final size in AppButtonSize.values)
          AppButton(label: size.name, size: size, onPressed: () {}),
        AppIconButton(
          icon: Icons.settings,
          label: 'Settings',
          onPressed: () {},
          badge: true,
        ),
        const AppIconButton(
          icon: Icons.close,
          label: 'Disabled',
          onPressed: null,
        ),
        AppCard(
          onTap: () {},
          child: Column(
            children: [
              const MoneyText(money: Money.piastres(125050)),
              const MoneyText(money: Money.piastres(125050), obscured: true),
              AnimatedMoneyText(
                money: Money.piastres(alternateAmount ? 125050 : -8500),
              ),
              AppButton(
                label: 'Change amount',
                onPressed: () =>
                    setState(() => alternateAmount = !alternateAmount),
              ),
              StatePill(
                label: 'On track',
                icon: Icons.check,
                color: t.color.success,
              ),
            ],
          ),
        ),
        const AppTextField(label: 'Amount', helper: 'Enter an amount'),
        const AppTextField(label: 'Invalid', error: 'Check this value'),
        const AppTextField(label: 'Disabled field', enabled: false),
        IconColorPicker(
          iconKey: selectedIcon,
          colorHex: selectedColor,
          onIconChanged: (value) => setState(() => selectedIcon = value),
          onColorChanged: (value) => setState(() => selectedColor = value),
        ),
        const SectionHeader(title: 'Filters'),
        AppFilterChips(
          options: const {1: 'Income', 2: 'Expense'},
          selected: selected,
          onChanged: (id, value) => setState(() {
            if (value) {
              selected.add(id);
            } else {
              selected.remove(id);
            }
          }),
        ),
        const LoadingSkeleton(shape: SkeletonShape.card),
        SizedBox(height: t.space.sm),
        const LoadingSkeleton(shape: SkeletonShape.row),
        SizedBox(height: t.space.sm),
        const LoadingSkeleton(shape: SkeletonShape.donut),
        EmptyState(
          title: 'No items',
          message: 'Add your first item',
          actionLabel: 'Add',
          onAction: () {},
        ),
        ErrorState(
          message: 'Could not load',
          retryLabel: 'Retry',
          onRetry: () {},
        ),
        for (final kind in AppSnackbarKind.values)
          Builder(
            builder: (context) => AppButton(
              label: 'Snackbar ${kind.name}',
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                AppSnackbar.build(
                  context,
                  message: kind.name,
                  kind: kind,
                  actionLabel: 'Undo',
                  onAction: () {},
                ),
              ),
            ),
          ),
        AppButton(
          label: 'Dialog',
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => AppDialog(
              title: 'Confirm',
              body: const Text('Continue?'),
              actions: [
                AppButton(
                  label: 'Close',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
        AppButton(
          label: 'Sheet',
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            builder: (context) => AppSheet(
              title: 'Sheet',
              closeLabel: 'Close',
              body: const Text('Sheet content'),
              footer: AppButton(
                label: 'Done',
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
