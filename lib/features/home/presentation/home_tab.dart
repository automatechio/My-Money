// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/application/providers/safety_provider.dart';
import 'package:rasid/core/constants/app_constants.dart';
import 'package:rasid/core/icons/icon_palette.dart';
import 'package:rasid/core/icons/icon_registry.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/privacy_scope.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/strings/safety_strings.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/home/presentation/home_controller.dart';
import 'package:rasid/features/plans/plan_screens.dart';
import 'package:rasid/features/reconciliation/due_badge.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

/// Displays ledger-backed container totals and lets users change their order.
class HomeTab extends ConsumerWidget {
  const HomeTab({required this.controller, super.key});
  final ScrollController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = Theme.of(context).extension<AppTokens>()!;
    final containers = ref.watch(homeContainersProvider);
    final totals = ref.watch(homeTotalsProvider);
    final reorder = ref.watch(homeReorderProvider);
    ref.listen(homeReorderProvider, (previous, next) {
      if (next.hasError || next.value is FailureResult<void>) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppStrings.reorderError.tr)));
      }
    });
    final failed = containers.hasError || totals.hasError;
    final waiting = containers.isLoading || totals.isLoading;
    final rows = containers.value ?? const <MoneyContainer>[];
    final sums = totals.value ?? const <String, Money>{};
    final currencyCodes = sums.keys.toList()..sort();
    if (currencyCodes.isEmpty) currencyCodes.add(AppConstants.defaultCurrency);
    return Scaffold(
      body: CustomScrollView(
        controller: controller,
        slivers: [
          SliverAppBar(
            pinned: true,
            title: Text(AppStrings.home.tr),
            actions: [
              IconButton(
                tooltip: PrivacyScope.hidden(context)
                    ? SafetyStrings.show.tr
                    : SafetyStrings.privacy.tr,
                icon: Icon(
                  PrivacyScope.hidden(context)
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () async {
                  try {
                    await ref
                        .read(safetyProvider)
                        .hide(!PrivacyScope.hidden(context));
                  } on Exception {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(SafetyStrings.error.tr)),
                      );
                    }
                  }
                },
              ),
            ],
          ),
          SliverPadding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: tokens.space.screen,
            ),
            sliver: SliverList.list(
              children: [
                if (failed)
                  ErrorState(
                    message: AppStrings.homeLoadError.tr,
                    retryLabel: AppStrings.retry.tr,
                    onRetry: () {
                      ref.invalidate(homeContainersProvider);
                      ref.invalidate(homeTotalsProvider);
                    },
                  )
                else if (waiting)
                  const LoadingSkeleton(shape: SkeletonShape.card)
                else ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(tokens.radius.lg),
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                        colors: [
                          tokens.color.accentSubtle,
                          tokens.color.surfaceRaised,
                        ],
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsetsDirectional.all(tokens.space.card),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.account_balance_wallet_outlined,
                                color: tokens.color.accent,
                              ),
                              SizedBox(width: tokens.space.sm),
                              Expanded(
                                child: Text(
                                  AppStrings.netWorth.tr,
                                  style: tokens.text.label,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: tokens.space.sm),
                          for (final code in currencyCodes)
                            AnimatedMoneyText(
                              key: ValueKey('home-total-$code'),
                              money: sums[code] ?? Money.zero,
                              currencyCode: code,
                              style: tokens.text.displayL,
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (rows.isNotEmpty) ...[
                    SizedBox(height: tokens.space.sm),
                    const HomePlanSummary(),
                  ],
                  SizedBox(height: tokens.space.md),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppStrings.yourContainers.tr,
                          style: tokens.text.headingM,
                        ),
                      ),
                      IconButton(
                        tooltip: AppStrings.archivedContainers.tr,
                        icon: const Icon(Icons.inventory_2_outlined),
                        onPressed: () =>
                            context.push('/home/containers/archived'),
                      ),
                      if (rows.isNotEmpty)
                        IconButton.filledTonal(
                          tooltip: AppStrings.createContainer.tr,
                          icon: const Icon(Icons.add),
                          onPressed: () => context.push('/home/containers/new'),
                        ),
                    ],
                  ),
                  SizedBox(height: tokens.space.sm),
                  if (rows.isEmpty)
                    EmptyState(
                      key: const ValueKey('home-empty'),
                      title: AppStrings.yourContainers.tr,
                      message: AppStrings.emptyHome.tr,
                      actionLabel: AppStrings.createFirstContainer.tr,
                      onAction: () => context.push('/home/containers/new'),
                    ),
                  SizedBox(height: tokens.space.sm),
                ],
              ],
            ),
          ),
          if (!waiting && !failed && rows.isNotEmpty)
            SliverPadding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: tokens.space.screen,
              ),
              sliver: SliverReorderableList(
                key: const ValueKey('home-reorderable'),
                itemCount: rows.length,
                itemBuilder: (context, index) {
                  final row = rows[index];
                  return Padding(
                    key: ValueKey('home-card-${row.id}'),
                    padding: EdgeInsetsDirectional.only(
                      bottom: tokens.space.sm,
                    ),
                    child: _ContainerCard(
                      container: row,
                      index: index,
                      enabled: !reorder.isLoading,
                    ),
                  );
                },
                onReorder: (oldIndex, newIndex) {
                  if (reorder.isLoading) return;
                  final ids = rows.map((item) => item.id).toList();
                  if (newIndex > oldIndex) newIndex -= 1;
                  ids.insert(newIndex, ids.removeAt(oldIndex));
                  unawaited(
                    ref.read(homeReorderProvider.notifier).reorder(ids),
                  );
                },
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: tokens.space.xxl)),
        ],
      ),
    );
  }
}

class _ContainerCard extends StatelessWidget {
  const _ContainerCard({
    required this.container,
    required this.index,
    required this.enabled,
  });
  final MoneyContainer container;
  final int index;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppTokens>()!;
    final color = IconPalette.resolve(
      container.details.color,
      tokens.color.accent,
    );
    return AppCard(
      onTap: () => context.push('/home/container/${container.id}'),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color,
            child: DuoIcon(
              container.details.icon,
              color: IconPalette.foreground(color),
            ),
          ),
          SizedBox(width: tokens.space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(container.details.name, style: tokens.text.headingS),
                Text(
                  _typeLabel(container.details.type),
                  style: tokens.text.bodyS.copyWith(
                    color: tokens.color.textSecondary,
                  ),
                ),
                MoneyText(
                  money: container.balance,
                  currencyCode: container.details.currency,
                  style: tokens.text.headingS,
                ),
                RebalanceDueBadge(container: container),
              ],
            ),
          ),
          AppIconButton(
            icon: Icons.edit_outlined,
            label: AppStrings.editContainer.tr,
            onPressed: () =>
                context.push('/home/containers/${container.id}/edit'),
          ),
          ReorderableDelayedDragStartListener(
            key: ValueKey('home-drag-${container.id}'),
            index: index,
            enabled: enabled,
            child: Semantics(
              label: AppStrings.reorderContainer.tr,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: tokens.space.touchTarget,
                  minHeight: tokens.space.touchTarget,
                ),
                child: const Icon(Icons.drag_handle),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _typeLabel(ContainerType type) => switch (type) {
  ContainerType.cash => AppStrings.containerTypeCash.tr,
  ContainerType.bank => AppStrings.containerTypeBank.tr,
  ContainerType.card => AppStrings.containerTypeCard.tr,
  ContainerType.mobileWallet => AppStrings.containerTypeMobileWallet.tr,
  ContainerType.savings => AppStrings.containerTypeSavings.tr,
  ContainerType.other => AppStrings.containerTypeOther.tr,
};
