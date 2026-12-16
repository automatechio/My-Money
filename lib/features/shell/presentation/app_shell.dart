// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/safety_strings.dart';
import 'package:rasid/core/theme/app_color_scheme.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/core/theme/theme_controller.dart';
import 'package:rasid/features/updates/update_settings.dart';
import 'package:rasid/shared/presentation/widgets/app_overlays.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';

/// The four independent navigation stacks and global quick actions.
class AppShell extends StatelessWidget {
  const AppShell({
    required this.shell,
    required this.scrollControllers,
    super.key,
  });
  final StatefulNavigationShell shell;
  final List<ScrollController> scrollControllers;

  Future<void> _select(BuildContext context, int index) async {
    if (index == shell.currentIndex) {
      final controller = scrollControllers[index];
      if (controller.hasClients && controller.offset > 0) {
        if (MotionConfig.of(context).reducedMotion) {
          controller.jumpTo(0);
        } else {
          await controller.animateTo(
            0,
            duration: const AppMotion().fast,
            curve: const AppMotion().standard,
          );
        }
      }
      if (!context.mounted) return;
      shell.goBranch(index, initialLocation: true);
    } else {
      shell.goBranch(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    return Scaffold(
      body: shell,
      floatingActionButton: shell.currentIndex == 3
          ? null
          : FloatingActionButton(
              tooltip: AppStrings.quickAdd,
              backgroundColor: t.color.accent,
              foregroundColor: t.color.textOnAccent,
              onPressed: () => showQuickActions(context),
              child: const Icon(Icons.add),
            ),
      bottomNavigationBar: AppTabBar(
        index: shell.currentIndex,
        onSelect: (index) => _select(context, index),
      ),
    );
  }
}

/// Bottom navigation with a theme-aware moving indicator and accessible tabs.
class AppTabBar extends StatelessWidget {
  const AppTabBar({required this.index, required this.onSelect, super.key});
  final int index;
  final ValueChanged<int> onSelect;
  static const _labels = [
    AppStrings.home,
    AppStrings.plan,
    AppStrings.activity,
    AppStrings.settings,
  ];
  static const _icons = [
    Icons.account_balance_wallet_outlined,
    Icons.pie_chart_outline,
    Icons.list_alt_outlined,
    Icons.settings_outlined,
  ];
  static const _selectedIcons = [
    Icons.account_balance_wallet,
    Icons.pie_chart,
    Icons.list_alt,
    Icons.settings,
  ];
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    return Material(
      color: t.color.surface,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: t.space.space16,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth / _labels.length;
              return Stack(
                children: [
                  AnimatedPositionedDirectional(
                    start: width * index,
                    bottom: 0,
                    width: width,
                    height: t.space.borderWidth * 2,
                    duration: MotionConfig.of(context).duration(t.motion.base),
                    curve: t.motion.standard,
                    child: ColoredBox(color: t.color.accent),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < _labels.length; i++)
                        Expanded(
                          child: Semantics(
                            selected: i == index,
                            button: true,
                            child: InkWell(
                              onTap: () => onSelect(i),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AnimatedSwitcher(
                                    duration: MotionConfig.of(context)
                                        .duration(t.motion.fast),
                                    child: Icon(
                                      i == index
                                          ? _selectedIcons[i]
                                          : _icons[i],
                                      key: ValueKey(i == index),
                                      color: i == index
                                          ? t.color.accent
                                          : t.color.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    _labels[i],
                                    style: t.text.label.copyWith(
                                      color: i == index
                                          ? t.color.accentOnSubtle
                                          : t.color.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Shows quick actions and navigates after the sheet closes.
Future<void> showQuickActions(BuildContext context) async {
  final t = Theme.of(context).extension<AppTokens>()!;
  final motion = MotionConfig.of(context);
  final route = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: t.color.surface,
    sheetAnimationStyle: AnimationStyle(
      duration: motion.duration(t.motion.medium),
      reverseDuration: motion.duration(t.motion.medium),
    ),
    builder: (sheetContext) => AppSheet(
      title: AppStrings.quickAdd,
      closeLabel: AppStrings.close,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.shopping_bag_outlined),
            title: const Text(AppStrings.purchase),
            onTap: () => Navigator.pop(sheetContext, '/entry/purchase'),
          ),
          ListTile(
            leading: const Icon(Icons.south_west),
            title: const Text(AppStrings.income),
            onTap: () => Navigator.pop(sheetContext, '/entry/income'),
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: const Text(AppStrings.transfer),
            onTap: () => Navigator.pop(sheetContext, '/transfer'),
          ),
        ],
      ),
    ),
  );
  if (route != null && context.mounted) await context.push<void>(route);
}

/// Initial tab content while the feature screens are under development.
class PlaceholderTab extends StatelessWidget {
  const PlaceholderTab({
    required this.title,
    required this.message,
    required this.controller,
    super.key,
  });
  final String title, message;
  final ScrollController controller;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    return AppScaffold(
      title: title,
      scrollController: controller,
      children: [
        SizedBox(height: t.space.xxl),
        EmptyState(
          title: title,
          message: message,
          actionLabel: title == AppStrings.home
              ? AppStrings.createContainer
              : AppStrings.add,
          onAction: title == AppStrings.home
              ? () => context.push('/home/containers/new')
              : () => showQuickActions(context),
        ),
      ],
    );
  }
}

/// Placeholder destination for a future feature route.
class PlaceholderDestination extends StatelessWidget {
  const PlaceholderDestination({required this.title, super.key});
  final String title;
  @override
  Widget build(BuildContext context) =>
      AppScaffold(title: title, children: const [Text(AppStrings.placeholder)]);
}

/// Temporary live theme selector; persistence is implemented in A7.
class SettingsPlaceholder extends ConsumerWidget {
  const SettingsPlaceholder({required this.controller, super.key});
  final ScrollController controller;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeControllerProvider);
    final selected = themeState.value ?? AppThemeMode.dark;
    return AppScaffold(
      title: AppStrings.settings,
      scrollController: controller,
      children: [
        if (themeState.hasError)
          ListTile(
            title: const Text(AppStrings.settingsError),
            trailing: TextButton(
              onPressed: () => ref.invalidate(themeControllerProvider),
              child: const Text(AppStrings.retry),
            ),
          ),
        Text(
          AppStrings.appearance,
          style: Theme.of(context).extension<AppTokens>()!.text.headingM,
        ),
        for (final (mode, label, color) in [
          (AppThemeMode.dark, AppStrings.dark, AppColorScheme.dark.accent),
          (AppThemeMode.light, AppStrings.light, AppColorScheme.light.accent),
          (
            AppThemeMode.midnightGold,
            AppStrings.midnightGold,
            AppColorScheme.midnightGold.accent,
          ),
          (
            AppThemeMode.system,
            AppStrings.system,
            AppColorScheme.dark.textSecondary,
          ),
        ])
          ListTile(
            title: Text(label),
            leading: ExcludeSemantics(child: Icon(Icons.circle, color: color)),
            trailing: selected == mode ? const Icon(Icons.check) : null,
            selected: selected == mode,
            onTap: () async {
              final result = await ref
                  .read(themeControllerProvider.notifier)
                  .select(mode);
              if (result is FailureResult<void> && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text(AppStrings.settingsSaveError)),
                );
              }
            },
          ),
        for (final (label, path, icon) in [
          (SafetyStrings.plans, 'plan', Icons.calendar_month_outlined),
          (SafetyStrings.categories, 'categories', Icons.category_outlined),
          (
            SafetyStrings.notifications,
            'notifications',
            Icons.notifications_outlined,
          ),
          (SafetyStrings.lock, 'security', Icons.lock_outline),
          (SafetyStrings.backup, 'backup', Icons.save_alt),
        ])
          ListTile(
            leading: Icon(icon),
            title: Text(label),
            onTap: () => context.push('/settings/$path'),
          ),
        const UpdateSettings(),
      ],
    );
  }
}
