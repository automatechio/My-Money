// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/data/repositories/month_end_repository.dart';
import 'package:rasid/domain/engine/carry.dart';
import 'package:rasid/domain/engine/distribution_engine.dart';
import 'package:rasid/domain/engine/installment.dart';
import 'package:rasid/features/plans/plan_strings.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

final _repository = Provider(
  (ref) => MonthEndRepository(ref.watch(appDatabaseProvider)),
);
final monthReviewProvider = FutureProvider.autoDispose
    .family<MonthReview, String>(
      (ref, id) => ref.watch(_repository).review(id),
    );

class MonthEndScreen extends ConsumerStatefulWidget {
  const MonthEndScreen({required this.planId, super.key});
  final String planId;
  @override
  ConsumerState<MonthEndScreen> createState() => _CloseMonth();
}

class _CloseMonth extends ConsumerState<MonthEndScreen> {
  final choices = <String, Choice>{};
  bool busy = false;
  final labels = [
    'Archive only',
    'Keep existing funds',
    'From next income',
    'Share of remainder',
    'Scale with income',
  ];
  Widget line(String label, Money n) => Row(
    children: [
      Expanded(child: Text(label)),
      Flexible(child: MoneyText(money: n)),
    ],
  );
  Future<void> close(MonthReview review) async {
    if (busy) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: Text('Close and save report'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Wallet balances stay unchanged.'.tr),
            if (review.next == null && choices.isNotEmpty)
              Text('Confirm pending amounts in the next draft.'.tr),
            for (final a in review.actions)
              if (choices[a.id] case final c?)
                if (c.mode == CarryMode.proportional &&
                    review.nextIncome.isZero)
                  Text(
                    '${a.name.branchLabel} · ${'Calculated when income is added'.tr}',
                  )
                else
                  line(
                    a.name.branchLabel,
                    a.carry(review, c).amount(review.nextIncome),
                  ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(PlanStrings.cancel.tr),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(PlanStrings.confirm.tr),
          ),
        ],
      ),
    );
    if (!mounted || yes != true || busy) return;
    setState(() => busy = true);
    final result = await ref.read(_repository).settle(review, choices);
    if (!mounted) return;
    if (result is Success<String>) {
      context.go('/plan');
      return;
    }
    final failure = (result as FailureResult<String>).failure;
    final gap = switch (failure) {
      EarlyFundingFailure(:final shortfall) => shortfall,
      PlanOverAllocatedFailure(:final overage) => overage,
      _ => null,
    };
    setState(() {
      busy = false;
      choices.clear();
    });
    ref.invalidate(monthReviewProvider(widget.planId));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: gap == null
            ? Text(AppStrings.closeFailed.tr)
            : line('Shortfall'.tr, gap),
      ),
    );
  }

  Widget branch(MonthReview r, MonthAction a) {
    final stored = (r.data['decisions']! as Json)[a.id] as Json?;
    final saved = Carry.decode(stored?['spec'] as String?);
    final c =
        choices[a.id] ?? (mode: CarryMode.archive, bp: 5000, target: a.id);
    final spec = saved ?? a.carry(r, c);
    final next = r.closed
        ? Money.piastres((r.data['nextIncome'] as int?) ?? 0)
        : r.nextIncome;
    final amount = spec.bp == 0 ? Money.zero : spec.amount(next);
    final due = sumMoney(a.dues.map((i) => i.amount));
    return Card(
      child: ExpansionTile(
        title: Text(a.name.branchLabel),
        subtitle: line(PlanStrings.remaining.tr, a.remaining),
        children: [
          line('Original target'.tr, a.money('target')),
          line('Carried in'.tr, a.money('carry')),
          line('Net reallocation'.tr, a.money('adjustment')),
          line(PlanStrings.used.tr, a.money('used')),
          for (final i in a.dues)
            line('${i.name} · ${dateKey(i.anchor).dateLabel}', i.amount),
          if (a.rule == 'move_to_savings' || a.rule == 'rollover')
            Text('Review the old closing rule. No automatic transfer.'.tr),
          if (r.closed || a.remaining.value <= 0)
            Text(labels[spec.mode.index].tr)
          else
            DropdownButton<CarryMode>(
              value: c.mode,
              isExpanded: true,
              items: [
                for (final mode in CarryMode.values)
                  if (mode != CarryMode.proportional || r.income.value > 0)
                    DropdownMenuItem(
                      value: mode,
                      child: Text(labels[mode.index].tr),
                    ),
              ],
              onChanged: busy
                  ? null
                  : (m) => setState(() {
                      if (m == null || m == CarryMode.archive) {
                        choices.remove(a.id);
                      } else {
                        choices[a.id] = (mode: m, bp: c.bp, target: c.target);
                      }
                    }),
            ),
          if (!r.closed && c.mode == CarryMode.fraction)
            TextFormField(
              initialValue: (c.bp ~/ 100).toString(),
              decoration: InputDecoration(
                labelText: 'Share of remainder'.tr,
                suffixText: '%',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (v) {
                final p = Money.parse(Language.input(v));
                final n = p is Success<Money> ? p.value.value : 0;
                setState(
                  () => choices[a.id] = (
                    mode: c.mode,
                    bp: n > 0 && n <= 10000 ? n : 0,
                    target: c.target,
                  ),
                );
              },
            ),
          if (!r.closed && c.mode != CarryMode.archive && r.next != null)
            DropdownButton<String>(
              isExpanded: true,
              hint: Text('Choose branch'.tr),
              value: r.targets.any((l) => l.branchId == c.target)
                  ? c.target
                  : null,
              items: [
                for (final l in r.targets)
                  DropdownMenuItem(
                    value: l.branchId,
                    child: Text(l.name.branchLabel),
                  ),
              ],
              onChanged: (v) => setState(
                () => choices[a.id] = (mode: c.mode, bp: c.bp, target: v!),
              ),
            ),
          if (spec.mode != CarryMode.archive) ...[
            if (spec.mode == CarryMode.proportional && next.isZero)
              Text('Calculated when income is added'.tr)
            else
              line('To next period'.tr, amount),
            if (due.compareTo(amount) > 0)
              line('Unfunded dues'.tr, due - amount),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = monthReviewProvider(widget.planId);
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
            data: (r) {
              final invalid =
                  choices.values.any(
                    (c) =>
                        c.mode == CarryMode.fraction && c.bp == 0 ||
                        r.next != null &&
                            !r.targets.any((l) => l.branchId == c.target),
                  ) ||
                  choices.values.map((c) => c.target).toSet().length !=
                      choices.length;
              final preview =
                  !invalid && choices.isNotEmpty && !r.nextIncome.isZero
                  ? r.forecast(choices)
                  : null;
              final gap =
                  preview is FailureResult<DistributionResult> &&
                      preview.failure is PlanOverAllocatedFailure
                  ? (preview.failure as PlanOverAllocatedFailure).overage
                  : null;
              final cash = sumMoney(
                r.actions
                    .where((a) => choices[a.id]?.mode == CarryMode.funded)
                    .map((a) => a.remaining),
              );
              final short = !cash.isZero && cash.compareTo(r.funds) > 0;
              return [
                Text(
                  '${r.end.dateLabel} · ${'Wallet balances stay unchanged.'.tr}',
                ),
                line(PlanStrings.income.tr, r.income),
                line(PlanStrings.saved.tr, r.saved),
                if (r.data['previous'] case final int n)
                  line(AppStrings.previousSaved.tr, Money.piastres(n)),
                line(
                  PlanStrings.outside.tr,
                  Money.piastres(r.data['outside']! as int),
                ),
                Text(
                  '${AppStrings.onBudget.tr} ${r.actions.where((a) => !a.remaining.isNegative).length} / ${r.actions.length}',
                ),
                if (r.next != null) line('Next income'.tr, r.nextIncome),
                for (final a in r.actions) branch(r, a),
                if (preview is Success<DistributionResult>) ...[
                  Text('Next period after carry'.tr),
                  if (preview.value.pending)
                    line(
                      'Targets above current income'.tr,
                      preview.value.shortfall,
                    ),
                  for (final l in r.targets)
                    line(
                      l.name.branchLabel,
                      preview.value.limits[l.branchId]! +
                          Money.piastres(l.carriedIn) +
                          sumMoney(
                            r.actions
                                .where(
                                  (a) =>
                                      choices[a.id]?.mode == CarryMode.funded &&
                                      choices[a.id]?.target == l.branchId,
                                )
                                .map((a) => a.remaining),
                          ),
                    ),
                ],
                if (gap != null) line('Shortfall'.tr, gap),
                if (short) line('Shortfall'.tr, cash - r.funds),
                if (invalid)
                  Text('Review percentages and choose distinct branches.'.tr),
                if (!r.closed)
                  FilledButton(
                    onPressed: busy || short || invalid || gap != null
                        ? null
                        : () => close(r),
                    child: Text('Close and save report'.tr),
                  ),
                if (r.closed)
                  TextButton(
                    onPressed: () => context.push('/transfer'),
                    child: Text('Record a separate transfer'.tr),
                  ),
              ];
            },
          ),
    );
  }
}
