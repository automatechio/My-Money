// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/core/icons/icon_registry.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/strings/safety_strings.dart';
import 'package:rasid/core/theme/app_color_scheme.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/core/theme/appearance.dart';
import 'package:rasid/core/theme/theme_controller.dart';
import 'package:rasid/features/safety/capture_session.dart';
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
              tooltip: AppStrings.quickAdd.tr,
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
  static List<String> get _labels => [
    AppStrings.home.tr,
    AppStrings.plan.tr,
    AppStrings.activity.tr,
    AppStrings.settings.tr,
  ];
  static const _icons = ['wallet', 'chart-pie', 'list-bullets', 'gear'];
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
                                    child: DuoIcon(
                                      _icons[i],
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
      title: AppStrings.quickAdd.tr,
      closeLabel: AppStrings.close.tr,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.shopping_bag_outlined),
            title: Text(AppStrings.purchase.tr),
            onTap: () => Navigator.pop(sheetContext, '/entry/purchase'),
          ),
          ListTile(
            leading: const Icon(Icons.south_west),
            title: Text(AppStrings.income.tr),
            onTap: () => Navigator.pop(sheetContext, '/entry/income'),
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: Text(AppStrings.transfer.tr),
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
          actionLabel: title == AppStrings.home.tr
              ? AppStrings.createContainer.tr
              : AppStrings.add.tr,
          onAction: title == AppStrings.home.tr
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
      AppScaffold(title: title, children: [Text(AppStrings.placeholder.tr)]);
}

/// Temporary live theme selector; persistence is implemented in A7.
class SettingsPlaceholder extends ConsumerWidget {
  const SettingsPlaceholder({required this.controller, super.key});
  final ScrollController controller;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeControllerProvider);
    final mode = themeState.value ?? AppThemeMode.dark;
    final selected = mode == AppThemeMode.midnightGold
        ? AppThemeMode.dark
        : mode;
    final appearance = ref.watch(appearanceProvider);
    final brand =
        appearance.brand ??
        (mode == AppThemeMode.midnightGold ? Brand.gold : Brand.navy);
    Future<void> apply({Brand? palette, bool? arabic, bool? digits}) async {
      try {
        await ref
            .read(appearanceProvider.notifier)
            .update(brand: palette ?? brand, arabic: arabic, eastern: digits);
      } on Exception {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppStrings.settingsSaveError.tr)),
          );
        }
      }
    }

    return AppScaffold(
      title: AppStrings.settings.tr,
      scrollController: controller,
      children: [
        if (themeState.hasError)
          ListTile(
            title: Text(AppStrings.settingsError.tr),
            trailing: TextButton(
              onPressed: () => ref.invalidate(themeControllerProvider),
              child: Text(AppStrings.retry.tr),
            ),
          ),
        Text(
          AppStrings.appearance.tr,
          style: Theme.of(context).extension<AppTokens>()!.text.headingM,
        ),
        DropdownButtonFormField<bool>(
          initialValue: appearance.arabic,
          decoration: InputDecoration(labelText: 'Language'.tr),
          items: const [
            DropdownMenuItem(value: true, child: Text('العربية')),
            DropdownMenuItem(value: false, child: Text('English')),
          ],
          onChanged: (v) => apply(arabic: v),
        ),
        if (appearance.arabic)
          SwitchListTile(
            title: Text('Arabic digits'.tr),
            subtitle: Text(appearance.eastern ? '١٢٣' : '123'),
            value: appearance.eastern,
            onChanged: (v) => apply(digits: v),
          ),
        Text(
          'Theme'.tr,
          style: Theme.of(context).extension<AppTokens>()!.text.headingS,
        ),
        Wrap(
          spacing: Theme.of(context).extension<AppTokens>()!.space.sm,
          children: [
            for (final item in Brand.values)
              ChoiceChip(
                selected: brand == item,
                avatar: CircleAvatar(
                  backgroundColor: Color(
                    Theme.of(context).brightness == Brightness.dark
                        ? item.night
                        : item.day,
                  ),
                ),
                label: Text(item.label.tr),
                onSelected: (_) => apply(palette: item),
              ),
          ],
        ),
        Text(
          'Display mode'.tr,
          style: Theme.of(context).extension<AppTokens>()!.text.headingS,
        ),
        for (final (mode, label, color) in [
          (AppThemeMode.dark, AppStrings.dark.tr, AppColorScheme.dark.accent),
          (
            AppThemeMode.light,
            AppStrings.light.tr,
            AppColorScheme.light.accent,
          ),
          (
            AppThemeMode.system,
            AppStrings.system.tr,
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
                  SnackBar(content: Text(AppStrings.settingsSaveError.tr)),
                );
              }
            },
          ),
        const CaptureTile(),
        for (final (label, path, icon) in [
          (SafetyStrings.plans.tr, 'plan', Icons.calendar_month_outlined),
          (SafetyStrings.categories.tr, 'categories', Icons.category_outlined),
          (
            SafetyStrings.notifications.tr,
            'notifications',
            Icons.notifications_outlined,
          ),
          (SafetyStrings.lock.tr, 'security', Icons.lock_outline),
          (SafetyStrings.backup.tr, 'backup', Icons.save_alt),
        ])
          ListTile(
            leading: Icon(icon),
            title: Text(label),
            onTap: () async {
              if ((path == 'security' || path == 'backup') &&
                  !await ref.read(captureProvider.notifier).stop()) {
                return;
              }
              if (context.mounted) await context.push<void>('/settings/$path');
            },
          ),
        const UpdateSettings(),
      ],
    );
  }
}
