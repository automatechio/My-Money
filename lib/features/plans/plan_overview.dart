part of 'plan_screens.dart';

String _periodName(BuildContext context, MonthlyPlanRecord p) {
  final start = DateTime.parse(p.periodStart);
  final end = DateTime.parse(p.periodEnd);
  if (start.day == 1 && end == DateTime(start.year, start.month + 1, 0)) {
    return Language.digits(
      MaterialLocalizations.of(context).formatMonthYear(start),
    );
  }
  return '${p.periodStart.dateLabel} – ${p.periodEnd.dateLabel}';
}

class _PlanHeader extends ConsumerWidget {
  const _PlanHeader(this.plan, this.plans);
  final MonthlyPlanRecord plan;
  final List<MonthlyPlanRecord> plans;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final s = t.space;
    final today = ref.watch(_today);
    Future<void> choose() async {
      final id = await showModalBottomSheet<String>(
        context: context,
        useSafeArea: true,
        showDragHandle: true,
        builder: (c) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final p in plans)
                ListTile(
                  title: Text(_periodName(c, p)),
                  subtitle: Text(p.status.tr),
                  selected: p.id == plan.id,
                  trailing: p.id == plan.id ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(c, p.id),
                ),
            ],
          ),
        ),
      );
      if (context.mounted && id != null) {
        ref.read(selectedPlanProvider.notifier).choose(id);
      }
    }

    Future<void> manage() async {
      final pick = await showModalBottomSheet<String>(
        context: context,
        useSafeArea: true,
        showDragHandle: true,
        builder: (c) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: Text(_periodName(c, plan), style: t.text.headingS),
                subtitle: Text(plan.status.tr),
              ),
              if (plan.status != 'closed')
                ListTile(
                  leading: const Icon(Icons.tune),
                  title: Text(S.setup.tr),
                  onTap: () => Navigator.pop(c, 'setup'),
                ),
              ListTile(
                leading: const Icon(Icons.copy_outlined),
                title: Text(S.newPlan.tr),
                subtitle: Text(S.copyMonth.tr),
                onTap: () => Navigator.pop(c, 'new'),
              ),
              if (plan.status != 'closed') _SaveTemplate(plan.id),
              if (plan.status == 'active') ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.event_available_outlined),
                  title: Text(S.close.tr),
                  onTap: () => Navigator.pop(c, 'close'),
                ),
              ],
            ],
          ),
        ),
      );
      if (!context.mounted || pick == null) return;
      if (pick == 'new') {
        await _startPlan(context, today);
        return;
      }
      await context.push<void>(
        pick == 'setup'
            ? '/plan/setup?planId=${plan.id}'
            : '/plan/${plan.id}/close',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: s.sm,
      children: [
        Wrap(
          spacing: s.sm,
          runSpacing: s.sm,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton.icon(
              onPressed: choose,
              icon: const Icon(Icons.expand_more),
              label: Text(_periodName(context, plan), style: t.text.headingS),
            ),
            Text(
              plan.status.tr,
              style: t.text.label.copyWith(color: t.color.accent),
            ),
          ],
        ),
        Wrap(
          spacing: s.sm,
          runSpacing: s.sm,
          alignment: WrapAlignment.spaceBetween,
          children: [
            if (plan.status != 'closed')
              FilledButton.tonalIcon(
                icon: const Icon(Icons.add_card_outlined),
                label: Text(
                  plan.totalIncome > 0 ? 'Additional income'.tr : S.paid.tr,
                ),
                onPressed: () =>
                    context.push('/plan/income/new?planId=${plan.id}'),
              ),
            if (plan.status == 'active')
              TextButton.icon(
                icon: const Icon(Icons.tune),
                onPressed: manage,
                label: Text('Manage plan'.tr),
              )
            else
              TextButton.icon(
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(S.newPlan.tr),
                onPressed: () => _startPlan(context, today),
              ),
          ],
        ),
      ],
    );
  }
}

// Tajawal covers Eastern digits but lacks the Arabic decimal and group separators.
TextStyle _planDigits(TextStyle style) => style.copyWith(
  fontFamilyFallback: const [
    ...AppTextStyles.arabicFallback,
    'ArabicSeparators',
  ],
);

Widget _heroAmount(
  BuildContext context,
  String label,
  Money amount, {
  bool warning = false,
}) {
  final t = Theme.of(context).extension<AppTokens>()!;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: t.space.xs,
    children: [
      Text(label, style: t.text.bodyM),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: MoneyText(
          money: amount,
          style: _planDigits(t.text.numericL)
              .copyWith(color: warning ? t.color.error : t.color.accent),
        ),
      ),
    ],
  );
}

Widget _metric(BuildContext context, String label, Money amount, {Money? of}) {
  final t = Theme.of(context).extension<AppTokens>()!;
  return SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: t.space.space3,
      runSpacing: t.space.xs,
      children: [
        Text(label, style: t.text.bodyM),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MoneyText(
                money: amount,
                style: _planDigits(t.text.numericM),
                showCurrency: of == null,
              ),
              if (of != null) ...[
                Text(' / ', style: t.text.bodyM),
                MoneyText(money: of, style: _planDigits(t.text.numericM)),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
