import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/features/shell/presentation/app_shell.dart';
import 'package:rasid/shared/presentation/widgets/app_gallery.dart';

/// Owns the router and tab scroll controllers for the life of the provider.
final appRouterProvider = Provider<GoRouter>((ref) {
  final root = GlobalKey<NavigatorState>();
  final controllers = List.generate(4, (_) => ScrollController());
  GoRoute placeholder(String path, String title) => GoRoute(
    path: path,
    builder: (context, state) => PlaceholderDestination(title: title),
  );
  final router = GoRouter(
    navigatorKey: root,
    initialLocation: '/home',
    errorBuilder: (context, state) =>
        const PlaceholderDestination(title: AppStrings.notFound),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            AppShell(shell: shell, scrollControllers: controllers),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => PlaceholderTab(
                  title: AppStrings.home,
                  message: AppStrings.emptyHome,
                  controller: controllers[0],
                ),
                routes: [
                  placeholder('containers/new', AppStrings.home),
                  placeholder('containers/archived', AppStrings.home),
                  placeholder('containers/:containerId/edit', AppStrings.home),
                  placeholder('container/:containerId', AppStrings.home),
                  placeholder(
                    'container/:containerId/rebalance',
                    AppStrings.home,
                  ),
                  placeholder(
                    'container/:containerId/reconciliations',
                    AppStrings.home,
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/plan',
                builder: (context, state) => PlaceholderTab(
                  title: AppStrings.plan,
                  message: AppStrings.emptyPlan,
                  controller: controllers[1],
                ),
                routes: [
                  placeholder('setup', AppStrings.plan),
                  placeholder('income/new', AppStrings.income),
                  placeholder('branch/new', AppStrings.plan),
                  placeholder('branch/:branchId', AppStrings.plan),
                  placeholder('branch/:branchId/edit', AppStrings.plan),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/activity',
                builder: (context, state) => PlaceholderTab(
                  title: AppStrings.activity,
                  message: AppStrings.emptyActivity,
                  controller: controllers[2],
                ),
                routes: [placeholder('entry/:entryId', AppStrings.activity)],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) =>
                    SettingsPlaceholder(controller: controllers[3]),
                routes: [
                  placeholder('security', AppStrings.settings),
                  placeholder('categories', AppStrings.settings),
                  placeholder('backup', AppStrings.settings),
                ],
              ),
            ],
          ),
        ],
      ),
      placeholder('/entry/purchase', AppStrings.purchase),
      placeholder('/entry/income', AppStrings.income),
      placeholder('/transfer', AppStrings.transfer),
      if (kDebugMode)
        GoRoute(
          path: '/_gallery',
          builder: (context, state) => const AppGallery(),
        ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    for (final controller in controllers) {
      controller.dispose();
    }
  });
  return router;
});
