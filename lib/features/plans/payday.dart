part of 'plan_screens.dart';

final _sources = StreamProvider.autoDispose.family(
  (ref, (String, String) keys) => ref.watch(_repo).sources(keys.$1, keys.$2),
);

class PaydayScreen extends ConsumerStatefulWidget {
  const PaydayScreen({super.key, this.planId});
  final String? planId;
  @override
  ConsumerState<PaydayScreen> createState() => _Payday();
}

class _Payday extends ConsumerState<PaydayScreen> {
  final amount = TextEditingController(),
      label = TextEditingController(text: S.payday.tr);
  String? wallet, target;
  DateTime? when;
  bool busy = false, existing = false;
  @override
  void dispose() {
    amount.dispose();
    label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final plans = ref.watch(_plans);
    final plan = _chosen(plans.value ?? [], widget.planId);
    if (plan == null) return _waiting(plans.hasError || plans.hasValue);
    final wallets = ref.watch(homeContainersProvider);
    if (!wallets.hasValue) return _waiting(wallets.hasError);
    final choices = {
      for (final c in wallets.requireValue)
        if (c.details.currency == 'EGP') c.id: c.details.name,
    };
    if (choices.isEmpty) {
      return _page(S.paid.tr, [
        Text(S.noWallet.tr),
        AppButton(
          label: S.container.tr,
          onPressed: () => context.push('/home/containers/new'),
        ),
      ]);
    }
    final selected = choices.containsKey(wallet) ? wallet! : choices.keys.first;
    final limits = ref.watch(_limits(plan.id)).value ?? [];
    final names = {
      for (final b in ref.watch(_branches).value ?? <BranchRecord>[]) b.id: b,
    };
    final start = DateTime.parse(plan.periodStart),
        end = DateTime.parse(plan.periodEnd);
    final today = ref.watch(_today);
    final date =
        when ??
        (today.isBefore(start)
            ? start
            : today.isAfter(end)
            ? end
            : today);
    return _page(S.paid.tr, [
      SegmentedToggle<bool>(
        options: {false: S.paidNew.tr, true: S.paidExisting.tr},
        value: existing,
        onChanged: busy ? null : (v) => setState(() => existing = v),
      ),
      Text(existing ? S.linkHint.tr : S.newHint.tr),
      _select(
        S.container.tr,
        selected,
        choices,
        (v) => setState(() => wallet = v),
      ),
      _select(
        S.distribution.tr,
        target ?? '',
        {
          '': S.byPlan.tr,
          for (final l in limits)
            if (names.containsKey(l.branchId))
              l.branchId: names[l.branchId]!.name.branchLabel,
        },
        (v) => setState(() => target = v.isEmpty ? null : v),
        symbols: names,
      ),
      if (existing)
        ..._recorded(plan.id, selected)
      else ...[
        _number(S.amount.tr, amount),
        AppTextField(label: S.label.tr, controller: label),
        ListTile(
          title: Text(planDate(date).dateLabel),
          leading: const Icon(Icons.calendar_today),
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: date,
              firstDate: start,
              lastDate: end,
            );
            if (mounted && d != null) setState(() => when = d);
          },
        ),
        AppButton(
          label: S.save.tr,
          isLoading: busy,
          onPressed: () async {
            if (busy) return;
            setState(() => busy = true);
            final response = await ref
                .read(planCommandsProvider)
                .addIncome(
                  plan.id,
                  containerId: selected,
                  amount: Money.piastres(parseField(amount.text) ?? 0),
                  label: label.text,
                  date: date,
                  target: target,
                );
            if (!context.mounted) return;
            setState(() => busy = false);
            if (_ok(context, response)) context.pop();
          },
        ),
      ],
    ]);
  }

  List<Widget> _recorded(String plan, String wallet) {
    final data = ref.watch(_sources((plan, wallet)));
    if (data.hasError) return [Text(S.loadingError.tr)];
    if (!data.hasValue) return [const LinearProgressIndicator()];
    if (data.requireValue.isEmpty) return [Text(S.noSources.tr)];
    return [
      for (final row in data.requireValue)
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(row.title),
              _line(
                row.kind == 'adjustment' ? S.synced.tr : S.income.tr,
                Money.piastres(row.amount),
              ),
              Text(planDate(row.occurredAt.toLocal()).dateLabel),
              AppButton(
                label: S.linkAction.tr,
                variant: AppButtonVariant.tonal,
                onPressed: busy ? null : () => _link(plan, row),
              ),
            ],
          ),
        ),
    ];
  }

  Future<void> _link(String plan, EntryRecord row) async {
    if (busy || !await _confirm(context, S.linkConfirm.tr) || !mounted) return;
    setState(() => busy = true);
    final result = await ref
        .read(planCommandsProvider)
        .linkExisting(plan, row, target: target);
    if (!mounted) return;
    setState(() => busy = false);
    if (_ok(context, result)) context.pop();
  }
}
