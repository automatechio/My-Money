part of 'plan_screens.dart';

final _usage = StreamProvider.autoDispose.family(
  (ref, String id) => ref.watch(_repo).watchUsage(id),
);
final _unplanned = StreamProvider.autoDispose.family(
  (ref, String id) => ref.watch(_repo).watchUnplanned(id),
);
final _tagged = StreamProvider.autoDispose.family(
  (ref, (String, String) ids) => ref.watch(_repo).tagged(ids.$1, ids.$2),
);

class _CreatePlan extends ConsumerWidget {
  const _CreatePlan({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppButton(label: S.create.tr, onPressed: () => _startPlan(context, date));
}

final selectedPlanProvider = NotifierProvider<SelectedPlan, String?>(
  SelectedPlan.new,
);

class SelectedPlan extends Notifier<String?> {
  @override
  String? build() => null;
  void choose(String? id) => state = id;
}

class PlanTab extends ConsumerStatefulWidget {
  const PlanTab({required this.controller, super.key});
  final ScrollController controller;
  @override
  ConsumerState<PlanTab> createState() => _PlanTabState();
}

class _PlanTabState extends ConsumerState<PlanTab> {
  @override
  Widget build(BuildContext context) {
    final data = ref.watch(_plans);
    final plans = data.value ?? [];
    final current =
        _chosen(plans, ref.watch(selectedPlanProvider)) ?? _chosen(plans, null);
    final today = ref.watch(_today);
    final tokens = Theme.of(context).extension<AppTokens>()!;
    return AppScaffold(
      title: S.plan.tr,
      scrollController: widget.controller,
      children: [
        if (data.hasError)
          ErrorState(
            message: S.loadingError.tr,
            retryLabel: S.retry.tr,
            onRetry: () => ref.invalidate(_plans),
          )
        else if (!data.hasValue)
          const LoadingSkeleton(shape: SkeletonShape.card)
        else if (current == null) ...[
          AppCard(child: Text(S.intro.tr)),
          SizedBox(height: tokens.space.md),
          _CreatePlan(date: today),
        ] else ...[
          _select(S.period.tr, current.id, {
            for (final p in plans)
              p.id:
                  '${p.periodStart.dateLabel} – ${p.periodEnd.dateLabel} · ${p.status.tr}',
          }, (id) => ref.read(selectedPlanProvider.notifier).choose(id)),
          SizedBox(height: tokens.space.sm),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              if (current.status == 'active')
                IconButton(
                  tooltip: S.setup.tr,
                  icon: const Icon(Icons.tune),
                  onPressed: () =>
                      context.push('/plan/setup?planId=${current.id}'),
                ),
              if (current.status != 'closed')
                TextButton.icon(
                  icon: const Icon(Icons.add_card_outlined),
                  label: Text(
                    current.totalIncome > 0
                        ? 'Additional income'.tr
                        : S.paid.tr,
                  ),
                  onPressed: () =>
                      context.push('/plan/income/new?planId=${current.id}'),
                ),
              TextButton.icon(
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(S.newPlan.tr),
                onPressed: () => _startPlan(context, today),
              ),
            ],
          ),
          if (current.status == 'draft') ...[
            Text(current.totalIncome == 0 ? S.needsIncome.tr : S.readyDraft.tr),
            AppButton(
              label: current.periodStart.compareTo(planDate(today)) > 0
                  ? S.setup.tr
                  : 'Review and activate'.tr,
              onPressed: () => context.push('/plan/setup?planId=${current.id}'),
            ),
          ],
          if (current.status == 'closed')
            AppButton(
              label: S.monthEnd.tr,
              onPressed: () => context.push('/plan/${current.id}/close'),
            ),
          _Overview(plan: current),
          if (current.status == 'active') ...[
            ListTile(
              leading: const Icon(Icons.tune),
              title: Text(S.setup.tr),
              onTap: () => context.push('/plan/setup?planId=${current.id}'),
            ),
            ListTile(
              leading: const Icon(Icons.event_available_outlined),
              title: Text(S.close.tr),
              onTap: () => context.push('/plan/${current.id}/close'),
            ),
          ],
          SizedBox(height: tokens.space.space16),
        ],
      ],
    );
  }
}

class HomePlanSummary extends ConsumerWidget {
  const HomePlanSummary({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref
        .watch(_plans)
        .value
        ?.where((p) => p.status == 'active')
        .firstOrNull;
    final today = planDate(ref.watch(_today));
    final upcoming =
        ref
            .watch(_plans)
            .value
            ?.where(
              (p) =>
                  p.status == 'draft' &&
                  p.periodStart.compareTo(today) > 0 &&
                  p.totalIncome > 0,
            )
            .toList() ??
        [];
    return AppCard(
      onTap: () {
        ref.read(selectedPlanProvider.notifier).choose(active?.id);
        context.go('/plan');
      },
      child: Row(
        children: [
          Icon(
            Icons.donut_large_outlined,
            color: Theme.of(context).extension<AppTokens>()!.color.accent,
          ),
          SizedBox(width: Theme.of(context).extension<AppTokens>()!.space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (active == null)
                  Text(S.empty.tr)
                else
                  _Overview(plan: active, compact: true),
                for (final p in upcoming)
                  _line(
                    '${S.reservedFor.tr} ${p.periodStart.dateLabel}',
                    Money.piastres(p.totalIncome),
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class _Overview extends ConsumerWidget {
  const _Overview({required this.plan, this.compact = false});
  final MonthlyPlanRecord plan;
  final bool compact;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(_usage(plan.id));
    if (data.hasError) {
      return ErrorState(
        message: S.loadingError.tr,
        retryLabel: S.retry.tr,
        onRetry: () => ref.invalidate(_usage(plan.id)),
      );
    }
    if (!data.hasValue) return const LoadingSkeleton(shape: SkeletonShape.card);
    final rows = data.requireValue;
    final outside = ref.watch(_unplanned(plan.id));
    if (outside.hasError) {
      return ErrorState(
        message: S.loadingError.tr,
        retryLabel: S.retry.tr,
        onRetry: () => ref.invalidate(_unplanned(plan.id)),
      );
    }
    if (!outside.hasValue) {
      return const LoadingSkeleton(shape: SkeletonShape.card);
    }
    final limits = ref.watch(_limits(plan.id)).value;
    final deposits = ref.watch(_incomes(plan.id)).value;
    final preview = plan.rulesVersion == 3 && limits != null && deposits != null
        ? previewPlan(limits, deposits, advisory: true)
        : null;
    final gap = preview is Success<DistributionResult>
        ? preview.value.shortfall
        : Money.zero;
    final items = outside.requireValue;
    final unplanned = outsideTotal(items);
    final totals = budgetTotals(
      rows,
      Money.piastres(plan.totalIncome),
      unplanned,
    );
    final reserved = sumMoney(
      rows.where((r) => r.slot?.saving == true).map((r) => r.slot!.saved),
    );
    final tokens = Theme.of(context).extension<AppTokens>()!;
    Future<void> detail(BranchUsage row) async {
      await context.push<void>('/plan/branch/${row.id}?planId=${plan.id}');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (compact)
          _line(S.monthlyBudgetLeft.tr, totals.left)
        else ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: tokens.space.sm,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      color: tokens.color.accent,
                    ),
                    SizedBox(width: tokens.space.sm),
                    Expanded(
                      child: Text(
                        'Monthly summary'.tr,
                        style: tokens.text.headingS,
                      ),
                    ),
                  ],
                ),
                _line(S.income.tr, Money.piastres(plan.totalIncome)),
                if (rows.any((r) => r.slot?.carry.isZero == false))
                  _line(
                    'Carried in'.tr,
                    sumMoney(rows.map((r) => r.slot?.carry ?? Money.zero)),
                  ),
                _line(
                  'Monthly spending'.tr,
                  unplanned + sumMoney(rows.map((r) => r.used)),
                ),
                const Divider(),
                _line(
                  totals.left.isNegative
                      ? 'Above monthly income'.tr
                      : S.left.tr,
                  totals.left.abs(),
                ),
                if (plan.rulesVersion >= 2 && !reserved.isZero) ...[
                  _line('Reserved savings'.tr, reserved),
                  _line('Available to spend'.tr, totals.left - reserved),
                ],
                Text(
                  periodCaption(
                    DateTime.parse(plan.periodStart),
                    DateTime.parse(plan.periodEnd),
                    ref.watch(_today),
                  ),
                ),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text('More details'.tr),
                  expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (plan.rulesVersion >= 2)
                      _line(
                        'Unpaid commitments'.tr,
                        sumMoney(
                          rows.map(
                            (r) => r.slot == null
                                ? Money.zero
                                : r.slot!.remaining - r.slot!.free,
                          ),
                        ),
                      ),
                    if (rows.isNotEmpty)
                      _line(
                        S.allocatedLeft.tr,
                        rows.fold(
                          Money.zero,
                          (sum, row) => sum + row.limit - row.used,
                        ),
                      ),
                    if (rows.isNotEmpty)
                      BudgetDonut(
                        weights: [for (final row in rows) row.limit.value],
                        colors: [
                          for (final row in rows)
                            IconPalette.resolve(row.color, tokens.color.accent),
                        ],
                        label: S.planned.tr,
                        onTap: (i) => detail(rows[i]),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (!gap.isZero)
            AppCard(
              child: Column(
                children: [
                  _shortfall(gap),
                  if (plan.status != 'closed')
                    TextButton.icon(
                      icon: const Icon(Icons.dashboard_customize_outlined),
                      onPressed: () => _startPlan(
                        context,
                        DateTime.parse(plan.periodStart),
                        draft: plan.id,
                      ),
                      label: Text('New split for this period'.tr),
                    ),
                ],
              ),
            )
          else if (!totals.available.isZero)
            _line(
              totals.available.isNegative ? S.over.tr : S.unassigned.tr,
              totals.available.abs(),
            ),
          if (items.isNotEmpty)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(S.outside.tr),
              subtitle: MoneyText(money: unplanned),
              trailing: items.isEmpty ? null : const Icon(Icons.expand_more),
              onTap: items.isEmpty
                  ? null
                  : () => showModalBottomSheet<void>(
                      context: context,
                      useSafeArea: true,
                      builder: (_) => _OutsideSheet(plan.id),
                    ),
            ),
          SizedBox(height: tokens.space.md),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('My branches'.tr, style: tokens.text.headingS),
              if (plan.status != 'closed')
                TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text(S.newBranch.tr),
                  onPressed: () => _addPeriodBranch(context, ref, plan.id),
                ),
            ],
          ),
          if (rows.isEmpty && plan.status != 'closed') Text(S.noBranches.tr),
          for (final row in rows)
            Padding(
              padding: EdgeInsetsDirectional.symmetric(
                vertical: tokens.space.sm,
              ),
              child: AppCard(
                onTap: () => detail(row),
                child: _BranchBody(row: row),
              ),
            ),
        ],
      ],
    );
  }
}

class _BranchBody extends StatelessWidget {
  const _BranchBody({required this.row});
  final BranchUsage row;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final progress = row.progress;
    final state = progress.state.name;
    final saved = row.kind == 'save';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: t.space.sm,
          children: [
            _symbol(context, row.icon, row.color),
            Text(row.name.branchLabel, style: t.text.headingS),
            if (!PrivacyScope.hidden(context) &&
                row.slot?.pending != true &&
                row.limit.value > 0)
              StatePill(
                label: Language.digits('${fieldAmount(progress.progressBp)}%'),
                icon: saved ? Icons.savings_outlined : Icons.pie_chart_outline,
                color: state == 'over' && !saved
                    ? t.color.error
                    : saved
                    ? t.color.success
                    : progress.progressBp >= row.alertAtBp
                    ? t.color.warning
                    : t.color.accent,
              ),
          ],
        ),
        SizedBox(height: t.space.sm),
        if (row.slot?.pending == true)
          Text('Target pending'.tr)
        else
          _line('Branch budget'.tr, row.limit),
        if (row.slot?.pending == true)
          const SizedBox.shrink()
        else if (saved && row.slot?.base.isZero == true)
          Text('No savings target'.tr)
        else
          ProgressBarWithPace(
            progressBp: progress.progressBp,
            elapsedBp: progress.elapsedBp,
            label:
                '${row.name.branchLabel} ${Language.digits(fieldAmount(progress.progressBp))}%',
          ),
        SizedBox(height: t.space.sm),
        _line(
          saved
              ? S.funded.tr
              : row.kind == 'bills'
              ? S.paidBills.tr
              : S.used.tr,
          saved && row.slot != null ? row.slot!.saved : row.used,
        ),
        if (row.slot case final slot?) ...[
          if (saved) _line('Spent from savings'.tr, row.used),
          if (!slot.incoming.isZero)
            _line('Coverage received'.tr, slot.incoming),
          if (!slot.outgoing.isZero) _line('Reallocated'.tr, slot.outgoing),
          if (slot.items.isNotEmpty) _line('Undivided balance'.tr, slot.free),
        ],
        if (row.slot?.pending != true && row.used.compareTo(row.limit) > 0)
          _line('Above target'.tr, row.used - row.limit)
        else if ((!saved || row.slot == null) && row.slot?.pending != true)
          _line(
            row.kind == 'debt' ? S.debt.tr : S.remaining.tr,
            progress.remaining,
          ),
        if (row.kind == 'spend' && row.slot?.pending != true)
          _line(S.daily.tr, progress.safePerDay),
        if (!saved &&
            row.slot?.pending != true &&
            progress.aheadOfPace.value > 0)
          _line(S.ahead.tr, progress.aheadOfPace),
      ],
    );
  }
}

class BranchDetailScreen extends ConsumerWidget {
  const BranchDetailScreen({required this.branchId, this.planId, super.key});
  final String branchId;
  final String? planId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(_plans).value ?? [];
    final plan = _chosen(plans, planId);
    if (plan == null) return _waiting(plans.isNotEmpty);
    final data = ref.watch(_usage(plan.id));
    final row = data.value?.where((r) => r.id == branchId).firstOrNull;
    if (row == null) return _waiting(data.hasValue || data.hasError);
    final entries = ref.watch(_tagged((plan.id, branchId)));
    return _page(row.name.branchLabel, [
      AppCard(child: _BranchBody(row: row)),
      if (plan.status != 'closed')
        for (final limit
            in ref.watch(_limits(plan.id)).value ?? <PlanBranchLimitRecord>[])
          if (limit.branchId == row.id)
            ListTile(
              leading: const Icon(Icons.tune),
              title: Text('Branch settings'.tr),
              subtitle: Text(S.periodOptions.tr),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) =>
                      BranchEditorScreen(branchId: branchId, period: limit),
                ),
              ),
            ),
      if (plan.status == 'active' &&
          plan.periodStart.compareTo(planDate(ref.watch(_today))) <= 0 &&
          plan.periodEnd.compareTo(planDate(ref.watch(_today))) >= 0)
        AppButton(
          label: 'Spend from this branch'.tr,
          leadingIcon: Icons.add,
          onPressed: () => context.push('/entry/purchase?branchId=$branchId'),
        ),

      if ((plan.status != 'closed' || plan.rulesVersion >= 2) &&
          row.kind != 'save')
        for (final limit
            in ref.watch(_limits(plan.id)).value ?? <PlanBranchLimitRecord>[])
          if (limit.branchId == row.id) _Installments(plan, limit, row.slot),
      if (row.kind == 'save' && row.slot?.base.isZero != true)
        SavingsProgress(progressBp: row.progress.progressBp),
      if (row.kind == 'debt')
        ProgressBarWithPace(
          progressBp: 10000 - row.progress.progressBp,
          elapsedBp: 0,
          label: S.debt.tr,
        ),
      ExpansionTile(
        title: Text(S.history.tr),
        children: [
          for (final p
              in plans
                  .where((p) => p.periodStart.compareTo(plan.periodStart) <= 0)
                  .take(6))
            _History(plan: p, branchId: branchId),
        ],
      ),
      Text(
        S.activity.tr,
        style: Theme.of(context).extension<AppTokens>()!.text.headingS,
      ),
      if (entries.hasError)
        Text(S.loadingError.tr)
      else if (!entries.hasValue)
        const LoadingSkeleton(shape: SkeletonShape.row)
      else if (entries.requireValue.isEmpty)
        Text(S.noEntries.tr)
      else
        for (final entry in entries.requireValue)
          ListTile(
            title: Text(entry.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(planDate(entry.occurredAt.toLocal()).dateLabel),
                if (entry.installment != null)
                  for (final i in row.slot?.items ?? <Installment>[])
                    if (i.id == entry.installment) Text(i.name),
                for (final donor in decodeCoverage(entry.coverage).entries)
                  _line(
                    donor.key.isEmpty
                        ? 'Unallocated income'.tr
                        : data.requireValue
                                  .where((r) => r.id == donor.key)
                                  .firstOrNull
                                  ?.name
                                  .branchLabel ??
                              S.history.tr,
                    donor.value,
                  ),
              ],
            ),
            trailing: MoneyText(money: Money.piastres(entry.amount)),
            onTap: () => context.push('/activity/entry/${entry.id}'),
          ),
    ]);
  }
}

class _History extends ConsumerWidget {
  const _History({required this.plan, required this.branchId});
  final MonthlyPlanRecord plan;
  final String branchId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final row = ref
        .watch(_usage(plan.id))
        .value
        ?.where((r) => r.id == branchId)
        .firstOrNull;
    if (row == null) return const SizedBox.shrink();
    return Column(
      children: [
        _line(
          plan.periodStart,
          row.slot?.saving == true ? row.slot!.saved : row.used,
        ),
        ProgressBarWithPace(
          progressBp: row.progress.progressBp,
          elapsedBp: 0,
          label: plan.periodStart,
        ),
      ],
    );
  }
}

class SavingsProgress extends StatefulWidget {
  const SavingsProgress({required this.progressBp, super.key});
  final int progressBp;
  @override
  State<SavingsProgress> createState() => _SavingsProgress();
}

class _SavingsProgress extends State<SavingsProgress>
    with SingleTickerProviderStateMixin {
  late final wave = AnimationController(vsync: this);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = MotionConfig.of(context);
    wave.duration = motion.motion.shimmer;
    if (motion.enableLooping &&
        TickerMode.valuesOf(context).enabled &&
        !PrivacyScope.hidden(context)) {
      wave.repeat();
    } else {
      wave.stop();
    }
  }

  @override
  void dispose() {
    wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (PrivacyScope.hidden(context)) return const SizedBox.shrink();
    final t = Theme.of(context).extension<AppTokens>()!;
    return Center(
      child: SizedBox(
        width: t.space.space16 * 2,
        height: t.space.space16 * 2.5,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(t.radius.lg),
          child: ColoredBox(
            color: t.color.surfaceRaised,
            child: CustomPaint(
              painter: _Water(wave, widget.progressBp, t.color.success),
              child: widget.progressBp >= 10000
                  ? Icon(
                      Icons.check_circle,
                      color: t.color.surface,
                      size: t.space.xxl,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _Water extends CustomPainter {
  _Water(this.wave, this.progress, this.color) : super(repaint: wave);
  final Animation<double> wave;
  final int progress;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * (1 - progress.clamp(0, 10000) / 10000);
    final amplitude = progress <= 0 || progress >= 10000
        ? 0.0
        : size.height * .04;
    final path = Path()..moveTo(0, size.height);
    for (int i = 0; i <= 48; i++) {
      final x = i / 48;
      path.lineTo(
        size.width * x,
        y + amplitude * math.sin(2 * math.pi * (x + wave.value)),
      );
    }
    path.lineTo(size.width, size.height);
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Water old) =>
      old.progress != progress || old.color != color || old.wave != wave;
}

String periodCaption(DateTime start, DateTime end, DateTime today) {
  int day(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  final count = day(end) - day(start) + 1;
  final current = day(today) - day(start) + 1;
  if (current < 1) return '${S.starts.tr} ${planDate(start).dateLabel}';
  final elapsed = current.clamp(1, count);
  return Language.digits(
    '${S.day.tr} $elapsed ${S.ofDays.tr} $count · ${S.elapsed.tr} ${fieldAmount(elapsed * 10000 ~/ count)}%',
  );
}

class _OutsideSheet extends ConsumerWidget {
  const _OutsideSheet(this.id);
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(_unplanned(id));
    if (data.hasError) {
      return ErrorState(
        message: S.loadingError.tr,
        retryLabel: S.retry.tr,
        onRetry: () => ref.invalidate(_unplanned(id)),
      );
    }
    if (!data.hasValue) return const LoadingSkeleton(shape: SkeletonShape.card);
    final rows = data.requireValue;
    return SafeArea(
      child: ListView.builder(
        itemCount: rows.length + 1,
        itemBuilder: (ctx, i) {
          if (i == 0) {
            return ListTile(
              title: Text(S.outside.tr),
              subtitle: Text(S.outsideHint.tr),
            );
          }
          final item = rows[i - 1], e = item.entry;
          return ListTile(
            title: Text(e.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.wallet} · ${e.kind == 'fee' ? S.feeKind.tr : S.purchaseKind.tr} · ${planDate(e.occurredAt.toLocal()).dateLabel}',
                ),
                MoneyText(
                  money: Money.piastres(e.amount),
                  currencyCode: item.currency,
                ),
                if (item.currency != 'EGP') Text(S.excluded.tr),
              ],
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final router = GoRouter.of(context);
              Navigator.pop(context);
              await router.push<void>('/activity/entry/${e.id}');
            },
          );
        },
      ),
    );
  }
}
