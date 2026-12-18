// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/application/providers/safety_provider.dart';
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
import 'package:rasid/features/safety/clear_device.dart';
import 'package:rasid/features/updates/update_settings.dart';
import 'package:rasid/shared/presentation/widgets/app_overlays.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';

part 'settings_hub.dart';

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
    final path = GoRouterState.of(context).uri.path;
    final inlineAdd =
        path == '/plan' ||
        (RegExp(r'^/plan/branch/[^/]+$').hasMatch(path) &&
            !path.endsWith('/new'));
    return _ExitGuard(
      index: shell.currentIndex,
      child: Scaffold(
        body: shell,
        floatingActionButton: shell.currentIndex == 3 || inlineAdd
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
      ),
    );
  }
}

class _ExitGuard extends StatefulWidget {
  const _ExitGuard({required this.child, required this.index});
  final int index;
  final Widget child;
  @override
  State<_ExitGuard> createState() => _ExitGuardState();
}

class _ExitGuardState extends State<_ExitGuard> {
  final timer = Stopwatch();
  @override
  void didUpdateWidget(_ExitGuard old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) timer.stop();
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: false,
    onPopInvokedWithResult: (didPop, result) async {
      if (didPop || GoRouter.of(context).canPop()) return;
      if (timer.isRunning && timer.elapsed < const Duration(seconds: 2)) {
        timer.stop();
        await SystemNavigator.pop();
        return;
      }
      timer
        ..reset()
        ..start();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Press back again to exit'.tr),
            duration: const Duration(seconds: 2),
          ),
        );
    },
    child: widget.child,
  );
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
          height: math.max(
            t.space.space16,
            t.space.iconSize +
                t.space.sm +
                MediaQuery.textScalerOf(context).scale(t.text.label.fontSize!) *
                    t.text.label.height!,
          ),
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
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: t.space.xs,
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        _labels[i],
                                        maxLines: 1,
                                        style: t.text.label.copyWith(
                                          color: i == index
                                              ? t.color.accentOnSubtle
                                              : t.color.textSecondary,
                                        ),
                                      ),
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
