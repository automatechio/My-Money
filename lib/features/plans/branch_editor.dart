part of 'plan_screens.dart';

class BranchEditorScreen extends ConsumerStatefulWidget {
  const BranchEditorScreen({super.key, this.branchId, this.period});
  final PlanBranchLimitRecord? period;
  final String? branchId;
  @override
  ConsumerState<BranchEditorScreen> createState() => _BranchEditor();
}

class _BranchEditor extends ConsumerState<BranchEditorScreen> {
  final name = TextEditingController(),
      limit = TextEditingController(text: '0.00'),
      alert = TextEditingController(text: '80.00');
  String icon = 'wallet', color = '#6B3FE7';
  String? linked;
  var kind = BranchKind.spend;
  var mode = LimitMode.percent;
  var rule = MonthEndRule.reset;
  bool loaded = false, busy = false;
  @override
  void dispose() {
    name.dispose();
    limit.dispose();
    alert.dispose();
    super.dispose();
  }

  void load(BranchRecord row) {
    name.text = row.name;
    icon = row.icon;
    color = row.color;
    linked = row.linkedContainerId;
    kind = BranchKind.values.firstWhere((v) => v.sqlValue == row.kind);
    mode = LimitMode.values.firstWhere((v) => v.sqlValue == row.limitMode);
    limit.text = fieldAmount(row.limitValue ?? 0);
    alert.text = fieldAmount(row.alertAtBp);
    rule = MonthEndRule.values.firstWhere(
      (v) => v.sqlValue == row.monthEndRule,
    );
    loaded = true;
  }

  Future<void> save() async {
    if (busy) return;
    setState(() => busy = true);
    final period = widget.period;
    if (period != null) {
      final saved = await ref
          .read(_repo)
          .editSettings(
            period,
            name: name.text,
            icon: icon,
            color: color,
            alert: parseField(alert.text) ?? 0,
            rule: rule,
            linked: linked,
            mode: mode,
            value: mode == LimitMode.remainder ? null : parseField(limit.text),
          );
      if (!mounted) return;
      setState(() => busy = false);
      if (_ok(context, saved)) Navigator.pop(context);
      return;
    }
    final result = await ref
        .read(planCommandsProvider)
        .save(
          id: widget.branchId,
          name: name.text,
          icon: icon,
          color: color,
          kind: kind,
          mode: mode,
          value: mode == LimitMode.remainder ? null : parseField(limit.text),
          linked: linked,
          rule: rule,
          alertAtBp: parseField(alert.text) ?? 0,
        );
    if (!mounted) return;
    setState(() => busy = false);
    if (_ok(context, result)) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final branches = ref.watch(_branches);
    final period = widget.period;
    final records = period == null
        ? null
        : ref.watch(_limits(period.planId)).value;
    final list = period == null
        ? branches.value ?? <BranchRecord>[]
        : [
            for (final l in records ?? <PlanBranchLimitRecord>[])
              BranchRecord(
                id: l.branchId,
                name: l.name,
                icon: l.icon,
                color: l.color,
                kind: l.kind,
                limitMode: l.limitMode,
                limitValue: l.limitValue,
                alertAtBp: l.alertAtBp,
                monthEndRule: l.monthEndRule,
                linkedContainerId: l.linkedContainerId,
                isArchived: 0,
                sortOrder: l.sortOrder,
                createdAt: l.createdAt,
                updatedAt: l.updatedAt,
              ),
          ];
    if (widget.branchId != null && !loaded) {
      final row = list.where((r) => r.id == widget.branchId).firstOrNull;
      if (row == null) return _waiting(branches.hasError || branches.hasValue);
      load(row);
    }
    final plans = ref.watch(_plans).value ?? [];
    final current = period != null
        ? plans.where((p) => p.id == period.planId).firstOrNull
        : plans.where((p) => p.status == 'active').firstOrNull ??
              plans.where((p) => p.status == 'draft').firstOrNull;
    final income = Money.piastres(current?.totalIncome ?? 0);
    final wallets = ref.watch(homeContainersProvider).value ?? [];
    final options = {
      for (final w in wallets)
        if (w.details.currency == 'EGP') w.id: w.details.name,
    };
    final raw = mode == LimitMode.remainder ? null : parseField(limit.text);
    final rules = [
      for (final b in list)
        if (b.id != widget.branchId)
          DistributionRule(
            branchId: b.id,
            mode: LimitMode.values.firstWhere((v) => v.sqlValue == b.limitMode),
            value: b.limitValue,
          ),
      DistributionRule(branchId: 'preview', mode: mode, value: raw),
    ];
    final preview = distributeIncome(
      income: income,
      rules: rules,
      advisory: current?.rulesVersion == 3,
    );
    return _page(S.branch.tr, [
      AppTextField(label: S.name.tr, controller: name),
      if (period == null)
        _select(S.kind.tr, kind, {
          BranchKind.spend: S.spend.tr,
          BranchKind.save: S.savings.tr,
          BranchKind.bills: S.bills.tr,
          BranchKind.debt: S.debtKind.tr,
        }, (v) => setState(() => kind = v)),
      SegmentedToggle(
        options: _modes,
        value: mode,
        onChanged: (next) => setState(() {
          if (mode != LimitMode.remainder && raw != null && next != mode) {
            final converted = convertLimit(raw, next, income);
            if (converted != null) {
              limit.text = fieldAmount(converted);
            } else if (next != LimitMode.remainder) {
              limit.clear();
            }
          }
          mode = next;
        }),
      ),
      if (mode != LimitMode.remainder)
        _number(S.value.tr, limit, () => setState(() {})),
      if (preview is Success<DistributionResult> && preview.value.pending)
        _shortfall(preview.value.shortfall)
      else if (preview is Success<DistributionResult>)
        _line(S.preview.tr, preview.value.limits['preview']!)
      else
        Text(_failure((preview as FailureResult<DistributionResult>).failure)),
      _select(S.linked.tr, options.containsKey(linked) ? linked! : '', {
        '': S.none.tr,
        ...options,
      }, (v) => setState(() => linked = v.isEmpty ? null : v)),
      _select(S.rule.tr, rule, {
        MonthEndRule.reset: S.reset.tr,
        MonthEndRule.rollover: S.rollover.tr,
        MonthEndRule.moveToSavings: S.move.tr,
      }, (v) => setState(() => rule = v)),
      _number(S.alert.tr, alert),
      IconColorPicker(
        iconKey: icon,
        colorHex: color,
        onIconChanged: (v) => setState(() => icon = v),
        onColorChanged: (v) => setState(() => color = v),
      ),
      AppButton(label: S.save.tr, isLoading: busy, onPressed: save),
    ]);
  }
}
