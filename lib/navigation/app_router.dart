// ignore_for_file: deprecated_member_use
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Center, CircularProgressIndicator;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/application/providers/container_repository_provider.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/containers/presentation/container_form_screen.dart';
import 'package:rasid/features/shell/presentation/app_shell.dart';
import 'package:rasid/shared/presentation/widgets/app_gallery.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';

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
                  GoRoute(
                    path: 'containers/new',
                    builder: (context, state) => const ContainerFormScreen(),
                  ),
                  placeholder('containers/archived', AppStrings.home),
                  GoRoute(
                    path: 'containers/:containerId/edit',
                    builder: (context, state) => _ContainerEditLoader(
                      id: state.pathParameters['containerId']!,
                    ),
                  ),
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

/// Loads the actual opening ledger amount, rather than the current balance.
final _containerEditorDataProvider = FutureProvider.autoDispose
    .family<(MoneyContainer?, Result<Money>), String>((ref, id) async {
      final repository = ref.watch(containerRepositoryProvider);
      final container = await repository.watchOne(id).first;
      final opening = await repository.getOpeningAmount(id);
      return (container, opening);
    });

class _ContainerEditLoader extends ConsumerWidget {
  const _ContainerEditLoader({required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(_containerEditorDataProvider(id));
    return result.when(
      loading: () => const AppScaffold(
        title: AppStrings.home,
        children: [Center(child: CircularProgressIndicator())],
      ),
      error: (error, stack) => _error(ref),
      data: (data) {
        if (data.$1 == null || data.$2 is! Success<Money>) return _error(ref);
        return ContainerFormScreen(
          initialContainer: data.$1,
          initialOpening: (data.$2 as Success<Money>).value,
        );
      },
    );
  }

  Widget _error(WidgetRef ref) => AppScaffold(
    title: AppStrings.home,
    children: [
      ErrorState(
        message: AppStrings.containerLoadError,
        retryLabel: AppStrings.retry,
        onRetry: () => ref.invalidate(_containerEditorDataProvider(id)),
      ),
    ],
  );
}
