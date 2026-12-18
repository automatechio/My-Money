part of 'plan_screens.dart';

typedef _Period = ({DateTime start, DateTime end});
String _dates(_Period p) =>
    '${planDate(p.start).dateLabel} – ${planDate(p.end).dateLabel}';

/// A wallet entry may optionally fund a plan. No writes until the entry is saved.
class IncomePlanner extends ConsumerStatefulWidget {
  const IncomePlanner({super.key, required this.date, required this.amount});
  final DateTime date;
  final Money amount;
  @override
  ConsumerState<IncomePlanner> createState() => IncomePlannerState();
}

class IncomePlannerState extends ConsumerState<IncomePlanner> {
  int? choice;
  List<TemplateRule>? rules;
  String? issue;
  @override
  void didUpdateWidget(IncomePlanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.amount != widget.amount || oldWidget.date != widget.date) {
      issue = null;
    }
  }

  ({DateTime anchor, String? id, List<TemplateRule>? rules})? selection;
  bool ready = false, closed = false;
  String defaultTitle = S.payday.tr;
  String? get validation => !ready
      ? S.loadingError.tr
      : closed
      ? 'This period is closed'.tr
      : selection != null && selection!.id == null && rules == null
      ? S.chooseStart.tr
      : null;

  Future<Result<void>> save(EntryDraft entry) async {
    final selected = selection;
    if (!ready ||
        selected == null ||
        (selected.id == null && selected.rules == null)) {
      setState(() => issue = S.chooseStart.tr);
      return const FailureResult(ValidationFailure());
    }
    final response = await ref
        .read(_repo)
        .fund(
          anchor: selected.anchor,
          planId: selected.id,
          containerId: entry.containerId,
          amount: entry.amount,
          label: entry.title,
          date: entry.occurredAt.toLocal(),
          rules: selected.rules,
          note: entry.note,
          requestId: entry.requestId,
        );
    if (response is FailureResult<String>) {
      if (mounted) {
        setState(() => issue = _incomeFailure(context, response.failure));
      }
      return FailureResult(response.failure);
    }
    if (!mounted) return const Success(null);
    ref
        .read(selectedPlanProvider.notifier)
        .choose((response as Success<String>).value);
    return const Success(null);
  }

  bool get walletOnly => ready && selection == null;
  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(_settings), plans = ref.watch(_plans);
    ready = false;
    if (settings.hasError || plans.hasError) {
      selection = null;
      return Text(S.loadingError.tr);
    }
    if (!settings.hasValue || !plans.hasValue) {
      return const LinearProgressIndicator();
    }
    final day = settings.requireValue.monthStartDay;
    final current = PlanPeriodCalculator.calculate(widget.date, day);
    final next = PlanPeriodCalculator.calculate(
      DateTime(current.start.year, current.start.month + 1, day),
      day,
    );
    MonthlyPlanRecord? match(_Period p) => plans.requireValue
        .where((v) => v.periodStart == planDate(p.start))
        .firstOrNull;
    final active = match(current);
    final selected =
        choice ?? (active != null && active.status != 'closed' ? 1 : 0);
    final p = selected == 2 ? next : current;
    final plan = match(p);
    ready = true;
    closed = selected != 0 && plan?.status == 'closed';
    selection = selected == 0
        ? null
        : (anchor: p.start, id: plan?.id, rules: plan == null ? rules : null);
    final extra = plan != null && plan.totalIncome > 0;
    defaultTitle = extra ? 'Additional income'.tr : S.payday.tr;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            S.budgetPeriod.tr,
            style: Theme.of(context).extension<AppTokens>()!.text.headingS,
          ),
          Wrap(
            spacing: Theme.of(context).extension<AppTokens>()!.space.sm,
            children: [
              for (final v in [1, 2, 0])
                ChoiceChip(
                  label: Text(
                    v == 0
                        ? 'Wallet only'.tr
                        : v == 1
                        ? S.thisPeriod.tr
                        : S.nextPeriod.tr,
                  ),
                  selected: selected == v,
                  onSelected: (_) => setState(() {
                    choice = v;
                    issue = null;
                    rules = null;
                  }),
                ),
            ],
          ),
          if (selected != 0) ...[
            Text(_dates(p)),
            if (plan?.status == 'closed')
              Text('This period is closed'.tr)
            else if (plan != null) ...[
              if (extra)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.add_circle_outline),
                  title: Text('Additional income'.tr),
                  subtitle: Text(
                    'Keep branches and recalculate automatically'.tr,
                  ),
                ),
              if (widget.amount.value <= 0x7fffffffffffffff - plan.totalIncome)
                _line(
                  'Income after saving'.tr,
                  Money.piastres(plan.totalIncome) + widget.amount,
                )
              else
                Text(S.invalid.tr),
              if (issue == null &&
                  !widget.amount.isZero &&
                  widget.amount.value <= 0x7fffffffffffffff - plan.totalIncome)
                _IncomePreview(plan, widget.amount),
            ] else ...[
              Text('Save as a draft, then activate it in Plan.'.tr),
              TextButton.icon(
                icon: const Icon(Icons.dashboard_customize_outlined),
                label: Text(rules == null ? S.chooseStart.tr : S.restart.tr),
                onPressed: () async {
                  final list = await Navigator.of(context)
                      .push<List<TemplateRule>>(
                        MaterialPageRoute(
                          builder: (ctx) => _page(S.chooseStart.tr, [
                            _StartOptions((r) => Navigator.pop(ctx, r)),
                          ]),
                        ),
                      );
                  if (mounted && list != null) {
                    setState(() {
                      rules = List.of(list);
                      issue = null;
                    });
                  }
                },
              ),
              if (rules != null && rules!.isEmpty) Text(S.blank.tr),
              for (final r in rules ?? <TemplateRule>[])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: _symbol(context, r.icon, r.color),
                  title: Text(r.name.branchLabel),
                  subtitle: Text(_ruleLabel(r)),
                ),
            ],
          ],
          if (issue != null)
            Text(
              issue!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    );
  }
}

typedef _Deposit = ({String wallet, int amount, EntryRecord? source});
final _eligibleIncome = StreamProvider.autoDispose.family(
  (ref, (_Period, String) key) =>
      ref.watch(_repo).periodSources(key.$1.start, key.$1.end, key.$2),
);

class _ChooseDeposit extends ConsumerStatefulWidget {
  const _ChooseDeposit(this.period, {this.wallet});
  final String? wallet;
  final _Period period;
  @override
  ConsumerState<_ChooseDeposit> createState() => _ChooseDepositState();
}

class _ChooseDepositState extends ConsumerState<_ChooseDeposit> {
  final amount = TextEditingController();
  late bool existing = widget.wallet != null;
  late String? wallet = widget.wallet;
  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wallets = ref.watch(homeContainersProvider);
    final choices = {
      for (final w in wallets.value ?? const <MoneyContainer>[])
        if (w.details.currency == 'EGP') w.id: w.details.name,
    };
    if (!wallets.hasValue) return _waiting(wallets.hasError);
    if (choices.isEmpty) {
      return _page(S.paid.tr, [
        Text(S.noWallet.tr),
        AppButton(
          label: S.container.tr,
          onPressed: () => context.push('/home/containers/new'),
        ),
      ]);
    }
    final id = choices.containsKey(wallet) ? wallet! : choices.keys.first;
    final value = parseField(amount.text) ?? 0;
    return _page(S.paid.tr, [
      Text(_dates(widget.period)),
      if (widget.wallet == null)
        SegmentedToggle<bool>(
          options: {false: S.paidNew.tr, true: S.paidExisting.tr},
          value: existing,
          onChanged: (v) => setState(() => existing = v),
        ),
      Text(existing ? S.existingHint.tr : S.newHint.tr),
      _select(S.container.tr, id, choices, (v) => setState(() => wallet = v)),
      if (existing)
        ref
            .watch(_eligibleIncome((widget.period, id)))
            .when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => Text(S.loadingError.tr),
              data: (items) => items.isEmpty
                  ? Text(S.noSources.tr)
                  : Column(
                      children: [
                        for (final e in items)
                          ListTile(
                            title: Text(e.title),
                            subtitle: Text(
                              planDate(e.occurredAt.toLocal()).dateLabel,
                            ),
                            trailing: MoneyText(
                              money: Money.piastres(e.amount),
                            ),
                            onTap: () async {
                              if (await _confirm(context, S.linkConfirm.tr) &&
                                  context.mounted) {
                                Navigator.pop(context, (
                                  wallet: id,
                                  amount: e.amount,
                                  source: e,
                                ));
                              }
                            },
                          ),
                      ],
                    ),
            )
      else ...[
        _number(S.amount.tr, amount, () => setState(() {})),
        Text('${S.payday.tr} · ${planDate(ref.watch(_today)).dateLabel}'),
        AppButton(
          label: S.chooseStart.tr,
          onPressed: value <= 0
              ? null
              : () => Navigator.pop(context, (
                  wallet: id,
                  amount: value,
                  source: null as EntryRecord?,
                )),
        ),
      ],
    ]);
  }
}

class _IncomePreview extends ConsumerWidget {
  const _IncomePreview(this.plan, this.additional);
  final MonthlyPlanRecord plan;
  String get id => plan.id;
  final Money additional;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final limits = ref.watch(_limits(id)).value;
    final income = ref.watch(_incomes(id)).value;
    if (limits == null || limits.isEmpty || income == null) {
      return const SizedBox.shrink();
    }
    try {
      final result = previewPlan(
        limits,
        income,
        additional: additional,
        advisory: plan.rulesVersion == 3,
      );
      if (result is FailureResult<DistributionResult>) {
        return Text(_incomeFailure(context, result.failure, preview: true));
      }
      final preview = (result as Success<DistributionResult>).value;
      if (preview.pending) return _shortfall(preview.shortfall);
      return ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text('New allocation'.tr),
        children: [
          for (final l in limits)
            _line(l.name.branchLabel, preview.limits[l.branchId]!),
          if (!preview.unassigned.isZero)
            _line(S.unassigned.tr, preview.unassigned),
        ],
      );
    } on RangeError {
      return Text(S.invalid.tr);
    }
  }
}
