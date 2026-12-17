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
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/containers/presentation/container_form_screen.dart';
import 'package:rasid/features/entries/entry_form.dart';
import 'package:rasid/features/entries/ledger_screen.dart';
import 'package:rasid/features/home/presentation/home_tab.dart';
import 'package:rasid/features/plans/plan_screens.dart';
import 'package:rasid/features/reconciliation/month_end_screen.dart';
import 'package:rasid/features/reconciliation/rebalance_screen.dart';
import 'package:rasid/features/reminders/reminder_screen.dart';
import 'package:rasid/features/safety/backup_screen.dart';
import 'package:rasid/features/safety/security_screen.dart';
import 'package:rasid/features/shell/presentation/app_shell.dart';
import 'package:rasid/features/transfers/transfer_screen.dart';
import 'package:rasid/shared/presentation/widgets/app_gallery.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';

/// Owns the router and tab scroll controllers for the life of the provider.
final appRouterProvider = Provider<GoRouter>((ref) {
  final root = GlobalKey<NavigatorState>();
  final controllers = List.generate(4, (_) => ScrollController());
  GoRoute page(String path, Widget Function(GoRouterState s) build) =>
      GoRoute(path: path, builder: (context, state) => build(state));
  final router = GoRouter(
    navigatorKey: root,
    initialLocation: '/home',
    errorBuilder: (context, state) =>
        PlaceholderDestination(title: AppStrings.notFound.tr),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            AppShell(shell: shell, scrollControllers: controllers),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) =>
                    HomeTab(controller: controllers[0]),
                routes: [
                  GoRoute(
                    path: 'containers/new',
                    builder: (context, state) => const ContainerFormScreen(),
                  ),
                  page(
                    'containers/archived',
                    (s) => const ArchivedContainers(),
                  ),
                  GoRoute(
                    path: 'containers/:containerId/edit',
                    builder: (context, state) => _ContainerEditLoader(
                      id: state.pathParameters['containerId']!,
                    ),
                  ),
                  page(
                    'container/:containerId',
                    (s) => LedgerScreen(
                      containerId: s.pathParameters['containerId']!,
                    ),
                  ),
                  page(
                    'container/:containerId/rebalance',
                    (s) => RebalanceScreen(
                      containerId: s.pathParameters['containerId']!,
                    ),
                  ),
                  page(
                    'container/:containerId/reconciliations',
                    (s) => ReconciliationHistoryScreen(
                      containerId: s.pathParameters['containerId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/plan',
                builder: (context, state) =>
                    PlanTab(controller: controllers[1]),
                routes: [
                  page(
                    ':planId/close',
                    (s) => MonthEndScreen(planId: s.pathParameters['planId']!),
                  ),
                  page(
                    'setup',
                    (s) => PlanSetupScreen(
                      planId: s.uri.queryParameters['planId'],
                    ),
                  ),
                  page(
                    'income/new',
                    (s) =>
                        PaydayScreen(planId: s.uri.queryParameters['planId']),
                  ),
                  page('branch/new', (s) => const BranchEditorScreen()),
                  page(
                    'branch/:branchId',
                    (s) => BranchDetailScreen(
                      branchId: s.pathParameters['branchId']!,
                      planId: s.uri.queryParameters['planId'],
                    ),
                  ),
                  page(
                    'branch/:branchId/edit',
                    (s) => BranchEditorScreen(
                      branchId: s.pathParameters['branchId'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/activity',
                builder: (context, state) =>
                    LedgerScreen(controller: controllers[2]),
                routes: [
                  page(
                    'entry/:entryId',
                    (s) => EntryDetail(id: s.pathParameters['entryId']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) =>
                    SettingsHub(controller: controllers[3]),
                routes: [
                  page('appearance', (s) => const AppearanceScreen()),
                  page('privacy', (s) => const PrivacyScreen()),
                  page(
                    'updates',
                    (s) => UpdatesScreen(
                      check: s.uri.queryParameters['check'] == '1',
                    ),
                  ),
                  page('notifications', (s) => const ReminderScreen()),
                  page('plan', (s) => const PlanSettingsScreen()),
                  page('security', (s) => const SecurityScreen()),
                  page('backup', (s) => const BackupScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
      page(
        '/entry/purchase',
        (s) => EntryForm(
          containerId: s.uri.queryParameters['containerId'],
          initialBranch: s.uri.queryParameters['branchId'],
        ),
      ),
      page(
        '/entry/income',
        (s) => EntryForm(
          income: true,
          containerId: s.uri.queryParameters['containerId'],
        ),
      ),
      page(
        '/transfer',
        (s) => TransferScreen(
          sourceId:
              s.uri.queryParameters['sourceId'] ??
              s.uri.queryParameters['containerId'],
          groupId: s.uri.queryParameters['groupId'],
          archiveSource: s.uri.queryParameters['archive'] == '1',
        ),
      ),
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
      loading: () => AppScaffold(
        title: AppStrings.home.tr,
        children: const [Center(child: CircularProgressIndicator())],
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
    title: AppStrings.home.tr,
    children: [
      ErrorState(
        message: AppStrings.containerLoadError.tr,
        retryLabel: AppStrings.retry.tr,
        onRetry: () => ref.invalidate(_containerEditorDataProvider(id)),
      ),
    ],
  );
}
