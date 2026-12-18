part of 'plan_screens.dart';

class _BranchSummary extends StatelessWidget {
  const _BranchSummary({
    required this.row,
    required this.plan,
    this.detail = false,
  });
  final BranchUsage row;
  final MonthlyPlanRecord plan;
  final bool detail;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final sp = t.space;
    final slot = row.slot;
    final progress = row.progress;
    final pending = slot?.pending == true;
    final hidden = PrivacyScope.hidden(context);
    final saved = row.kind == 'save';
    final bill = row.kind == 'bills';
    final actual = saved && slot != null ? slot.saved : row.used;
    final over = !pending && row.used.compareTo(row.limit) > 0;
    final label = saved
        ? 'Savings achieved'.tr
        : bill || row.kind == 'debt'
        ? 'Paid'.tr
        : 'Spent'.tr;
    final number = fieldAmount(progress.progressBp)
        .replaceFirst(RegExp(r'\.00$'), '');
    final pct = Language.digits('$number%');
    final value = over
        ? row.used - row.limit
        : saved
        ? actual
        : progress.remaining;
    final title = over
        ? 'Above target'.tr
        : saved
        ? label
        : row.kind == 'debt'
        ? 'Remaining this period'.tr
        : S.remaining.tr;
    final dates = _scheduled(
      slot?.items ?? [],
      DateTime.parse(plan.periodStart),
      DateTime.parse(plan.periodEnd),
      slot,
    );
    final next = dates.open.firstOrNull;
    final visibleProgress = !pending && !hidden && row.limit.value > 0;
    final showSavings = detail && saved && visibleProgress;
    final secondary = <Widget>[
      if (slot != null) ...[
        if (saved) _metric(context, 'Spent from savings'.tr, row.used),
        if (!slot.incoming.isZero)
          _metric(context, 'Coverage received'.tr, slot.incoming),
        if (!slot.outgoing.isZero)
          _metric(context, 'Reallocated'.tr, slot.outgoing),
        if (slot.items.isNotEmpty)
          _metric(context, 'Undivided balance'.tr, slot.free),
        if (!slot.carry.isZero) _metric(context, 'Carried in'.tr, slot.carry),
      ],
      if (!saved && !pending && progress.aheadOfPace.value > 0)
        _metric(context, S.ahead.tr, progress.aheadOfPace),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: sp.space3,
      children: [
        Wrap(
          spacing: sp.sm,
          runSpacing: sp.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _symbol(context, row.icon, row.color),
            Text(
              detail ? _periodName(context, plan) : row.name.branchLabel,
              style: detail ? t.text.bodyM : t.text.headingS,
            ),
            if (visibleProgress)
              Text(
                '$label $pct',
                style: t.text.label.copyWith(
                  color: over
                      ? t.color.error
                      : saved
                      ? t.color.success
                      : progress.progressBp >= row.alertAtBp
                      ? t.color.warning
                      : t.color.accent,
                ),
              ),
          ],
        ),
        if (pending) ...[
          Text(
            'Target pending until income covers the plan'.tr,
            style: t.text.bodyM,
          ),
          _metric(context, label, actual),
        ] else ...[
          if (detail) _heroAmount(context, title, value, warning: over),
          if (showSavings)
            SavingsProgress(progressBp: progress.progressBp)
          else if (visibleProgress)
            ProgressBarWithPace(
              progressBp: progress.progressBp,
              elapsedBp: progress.elapsedBp,
              label: '$label $pct',
            ),
          if (!detail && !saved && !hidden)
            _metric(
              context,
              '$label / ${'Branch budget'.tr}',
              actual,
              of: row.limit,
            )
          else ...[
            if (!saved || over) _metric(context, label, actual),
            if (!saved || row.limit.value > 0)
              _metric(context, 'Branch budget'.tr, row.limit)
            else
              Text('No savings target'.tr),
          ],
          if (!detail) _metric(context, title, value),
          if (detail && row.kind == 'spend' && plan.status == 'active')
            _metric(context, S.daily.tr, progress.safePerDay),
        ],
        if (bill && next != null && !hidden)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: sp.xs,
            children: [
              const Divider(),
              _metric(
                context,
                '${'Next payment'.tr} · ${dateKey(next.date).dateLabel}',
                slot!.outstanding(next.item),
              ),
              Text(next.item.name, style: t.text.bodyM),
            ],
          ),
        if (detail && secondary.isNotEmpty)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text('Branch breakdown'.tr),
            children: [Column(spacing: sp.sm, children: secondary)],
          ),
      ],
    );
  }
}

class _BranchActivity extends StatefulWidget {
  const _BranchActivity({
    super.key,
    required this.entries,
    required this.row,
    required this.rows,
  });
  final List<EntryRecord> entries;
  final BranchUsage row;
  final List<BranchUsage> rows;
  @override
  State<_BranchActivity> createState() => _BranchActivityState();
}

class _BranchActivityState extends State<_BranchActivity> {
  bool all = false;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final entries = widget.entries;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: t.space.space3,
        children: [
          for (final (i, entry)
              in entries.take(all ? entries.length : 3).indexed) ...[
            if (i > 0) const Divider(),
            InkWell(
              onTap: () => context.push('/activity/entry/${entry.id}'),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: t.space.touchTarget),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: t.space.xs,
                  children: [
                    _metric(context, entry.title, Money.piastres(entry.amount)),
                    Text(
                      [
                        planDate(entry.occurredAt.toLocal()).dateLabel,
                        for (final item
                            in widget.row.slot?.items ?? <Installment>[])
                          if (item.id == entry.installment) item.name,
                      ].join(' · '),
                      style: t.text.bodyS,
                    ),
                    for (final donor in decodeCoverage(entry.coverage).entries)
                      _metric(
                        context,
                        donor.key.isEmpty
                            ? 'Unallocated income'.tr
                            : widget.rows
                                      .where((r) => r.id == donor.key)
                                      .firstOrNull
                                      ?.name
                                      .branchLabel ??
                                  S.history.tr,
                        donor.value,
                      ),
                  ],
                ),
              ),
            ),
          ],
          if (entries.length > 3)
            TextButton(
              onPressed: () => setState(() => all = !all),
              child: Text(
                (all ? 'Show latest only' : 'View all transactions').tr,
              ),
            ),
        ],
      ),
    );
  }
}
