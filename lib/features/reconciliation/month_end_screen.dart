// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/icons/icon_palette.dart';
import 'package:rasid/core/icons/icon_registry.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/data/repositories/month_end_repository.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/home/presentation/home_controller.dart';
import 'package:rasid/features/plans/plan_strings.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

final _repository = Provider(
  (ref) => MonthEndRepository(ref.watch(appDatabaseProvider)),
);
final _review = FutureProvider.autoDispose.family<MonthReview, String>(
  (ref, id) => ref.watch(_repository).review(id),
);

class MonthEndScreen extends ConsumerStatefulWidget {
  const MonthEndScreen({required this.planId, super.key});
  final String planId;
  @override
  ConsumerState<MonthEndScreen> createState() => _CloseMonth();
}

class _CloseMonth extends ConsumerState<MonthEndScreen> {
  final sources = <String, String>{};
  bool busy = false;
  Future<void> close(MonthReview review) async {
    if (busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(PlanStrings.close.tr),
        content: Text(AppStrings.closeWarning.tr),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(PlanStrings.cancel.tr),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(PlanStrings.confirm.tr),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || busy) return;
    setState(() => busy = true);
    final result = await ref.read(_repository).close(review, sources);
    if (!mounted) return;
    if (result is Success<String>) {
      context.go('/plan/setup?planId=${result.value}');
      return;
    }
    setState(() {
      busy = false;
      sources.clear();
    });
    ref.invalidate(_review(widget.planId));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(AppStrings.closeFailed.tr)));
  }

  @override
  Widget build(BuildContext context) {
    final wallets = ref.watch(homeContainersProvider);
    final provider = _review(widget.planId);
    return AppScaffold(
      title: PlanStrings.monthEnd.tr,
      children: ref
          .watch(provider)
          .when(
            loading: () => [const LoadingSkeleton(shape: SkeletonShape.card)],
            error: (_, _) => [
              ErrorState(
                message: PlanStrings.loadingError.tr,
                retryLabel: PlanStrings.retry.tr,
                onRetry: () => ref.invalidate(provider),
              ),
            ],
            data: (r) => [
              ListTile(
                title: Text(r.end.dateLabel),
                subtitle: Text(
                  '${AppStrings.onBudget.tr} ${r.onBudget} / ${r.actions.length}',
                ),
              ),
              ListTile(
                title: Text(PlanStrings.saved.tr),
                subtitle: MoneyText(money: r.saved),
              ),
              if (r.previousSaved != null)
                ListTile(
                  title: Text(AppStrings.previousSaved.tr),
                  subtitle: MoneyText(money: r.previousSaved!),
                ),
              if (r.biggest != null)
                ListTile(
                  title: Text(
                    '${AppStrings.biggestOver.tr} · ${r.biggest?.branchLabel}',
                  ),
                  subtitle: MoneyText(money: r.overspend),
                ),
              for (final a in r.actions) ...[
                ListTile(
                  leading: DuoIcon(
                    a.icon,
                    color: IconPalette.resolve(
                      a.color,
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  title: Text(a.name.branchLabel),
                  subtitle: MoneyText(money: a.remaining),
                  trailing: Text(
                    a.rule == 'rollover'
                        ? PlanStrings.rollover.tr
                        : a.rule == 'move_to_savings' && a.remaining.value > 0
                        ? PlanStrings.move.tr
                        : PlanStrings.reset.tr,
                  ),
                ),
                if (a.rule == 'move_to_savings' && a.remaining.value > 0)
                  DropdownButtonFormField<String>(
                    key: ValueKey(a.id),
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: AppStrings.sourceWallet.tr,
                    ),
                    items: [
                      for (final w in wallets.value ?? const <MoneyContainer>[])
                        if (w.id != a.destination &&
                            w.details.currency == 'EGP')
                          DropdownMenuItem(
                            value: w.id,
                            child: Text(w.details.name),
                          ),
                    ],
                    onChanged: busy
                        ? null
                        : (id) {
                            if (id != null) setState(() => sources[a.id] = id);
                          },
                  ),
              ],
              FilledButton(
                onPressed:
                    busy ||
                        r.actions.any(
                          (a) =>
                              a.rule == 'move_to_savings' &&
                              a.remaining.value > 0 &&
                              !sources.containsKey(a.id),
                        )
                    ? null
                    : () => close(r),
                child: Text(PlanStrings.close.tr),
              ),
            ],
          ),
    );
  }
}
