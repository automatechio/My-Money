part of 'plan_screens.dart';

Future<void> planIncrease(BuildContext context, String wallet) async {
  final scope = ProviderScope.containerOf(context, listen: false);
  await _startPlan(context, scope.read(_today), wallet: wallet);
}

Future<void> _startPlan(
  BuildContext context,
  DateTime date, {
  String? draft,
  String? wallet,
  bool next = false,
}) async {
  final id = await Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) =>
          _PlanBuilder(date: date, draft: draft, next: next, wallet: wallet),
      fullscreenDialog: true,
    ),
  );
  if (id != null && draft == null && context.mounted) {
    final scope = ProviderScope.containerOf(context, listen: false);
    scope.read(selectedPlanProvider.notifier).choose(id);
    final closed =
        scope
            .read(_plans)
            .value
            ?.any((p) => p.id == id && p.status == 'closed') ??
        false;
    await context.push<void>(
      closed ? '/plan/$id/close' : '/plan/setup?planId=$id',
    );
  }
}

class _PlanBuilder extends ConsumerStatefulWidget {
  const _PlanBuilder({
    required this.date,
    this.template,
    this.original,
    this.draft,
    this.wallet,
    required this.next,
  });
  final List<TemplateRule>? template;
  final String? original;
  final bool next;
  final DateTime date;
  final String? draft, wallet;
  @override
  ConsumerState<_PlanBuilder> createState() => _PlanBuilderState();
}

class _PlanBuilderState extends ConsumerState<_PlanBuilder> {
  _Deposit? deposit;
  List<TemplateRule>? rules;
  late bool nextPeriod = widget.next;
  DateTime get anchor {
    if (!nextPeriod) return widget.date;
    final start = PlanPeriodCalculator.calculate(
      widget.date,
      ref.read(_settings).requireValue.monthStartDay,
    ).start;
    return DateTime(start.year, start.month + 1, start.day);
  }

  late final templateName = TextEditingController(text: widget.original);
  final sample = TextEditingController();
  bool busy = false;
  @override
  void initState() {
    super.initState();
    if (widget.template != null) rules = List.of(widget.template!);
    if (widget.draft != null) {
      final current = _chosen(ref.read(_plans).value ?? [], widget.draft);
      if (current != null) sample.text = fieldAmount(current.totalIncome);
    }
  }

  @override
  void dispose() {
    templateName.dispose();
    sample.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    final selected = List<TemplateRule>.of(rules!);
    if (widget.template != null) {
      final name = templateName.text.trim();
      if (widget.original != null && !await _confirm(context, S.overwrite.tr)) {
        return;
      }
      if (!mounted) return;
      setState(() => busy = true);
      try {
        await ref
            .read(_library)
            .save(
              name,
              selected,
              replace: widget.original != null,
              originalName: widget.original,
            );
        if (!mounted) return;
        ref.invalidate(_personal);
        Navigator.pop(context);
      } catch (e) {
        if (mounted) {
          setState(() => busy = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                e is FormatException
                    ? 'Choose a unique template name and add at least one branch.'
                          .tr
                    : S.unavailable.tr,
              ),
            ),
          );
        }
      }
      return;
    }
    final draft = widget.draft;
    if (draft != null &&
        !await _confirm(
          context,
          'Keep income and replace this period’s targets? Used branches and carry are protected.'
              .tr,
        )) {
      return;
    }
    if (!mounted) return;
    setState(() => busy = true);
    final commands = ref.read(planCommandsProvider);
    if (draft != null) {
      final result = await commands.replaceDraft(draft, selected);
      if (!mounted) return;
      if (result is Success<void>) {
        Navigator.pop(context, draft);
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.cannotRemove.tr)));
    } else {
      final pay = deposit;
      final result = pay == null
          ? await commands.create(anchor, rules: selected)
          : await ref
                .read(_repo)
                .fund(
                  anchor: PlanPeriodCalculator.calculate(
                    anchor,
                    ref.read(_settings).requireValue.monthStartDay,
                  ).start,
                  containerId: pay.wallet,
                  amount: Money.piastres(pay.amount),
                  label: S.payday.tr,
                  date: widget.date,
                  source: pay.source,
                  rules: selected,
                );
      if (!mounted) return;
      if (_ok(context, result) && result is Success<String>) {
        Navigator.pop(context, result.value);
        return;
      }
    }
    setState(() => busy = false);
  }

  Future<void> edit([int? index]) async {
    final list = rules!;
    final next = await showDialog<TemplateRule>(
      context: context,
      builder: (_) => _RuleDialog(index == null ? null : list[index]),
    );
    if (!mounted || next == null) return;
    final updated = List<TemplateRule>.of(list);
    if (index == null) {
      updated.add(next);
    } else {
      updated[index] = next;
    }
    if (!TemplateRule.validSet(updated)) {
      final message =
          updated.where((r) => r.mode == LimitMode.remainder).length > 1
          ? S.tooMany.tr
          : S.invalidRule.tr;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    setState(() => rules = updated);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(_settings);
    if (!settings.hasValue) return _waiting(settings.hasError);
    final period = PlanPeriodCalculator.calculate(
      anchor,
      settings.requireValue.monthStartDay,
    );
    final occupied = widget.template != null || widget.draft != null
        ? null
        : ref
              .watch(_plans)
              .value
              ?.where(
                (p) =>
                    p.periodStart.compareTo(planDate(period.end)) <= 0 &&
                    p.periodEnd.compareTo(planDate(period.start)) >= 0,
              )
              .firstOrNull;
    final list = rules;
    final title = list == null ? S.chooseStart.tr : S.customize.tr;
    return _page(widget.template != null ? S.personal.tr : title, [
      if (widget.template != null) ...[
        Text(S.deviceOnly.tr),
        TextField(
          controller: templateName,
          maxLength: 50,
          decoration: InputDecoration(labelText: S.templateName.tr),
        ),
      ] else ...[
        if (widget.draft == null)
          SegmentedToggle<bool>(
            options: {false: S.thisPeriod.tr, true: S.nextPeriod.tr},
            value: nextPeriod,
            onChanged: busy
                ? null
                : (v) => setState(() {
                    nextPeriod = v;
                    deposit = null;
                    sample.clear();
                  }),
          ),
        Text(
          '${planDate(period.start).dateLabel} – ${planDate(period.end).dateLabel}',
        ),
      ],
      if (occupied != null &&
          widget.wallet != null &&
          occupied.status != 'closed')
        AppButton(
          label: S.paidExisting.tr,
          onPressed: () async {
            await Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => PaydayScreen(
                  planId: occupied.id,
                  recordedWallet: widget.wallet,
                ),
              ),
            );
            if (context.mounted) Navigator.pop(context, occupied.id);
          },
        )
      else if (occupied != null)
        AppButton(
          label: S.openExisting.tr,
          onPressed: () => Navigator.pop(context, occupied.id),
        )
      else ...[
        if (widget.template == null && widget.draft == null)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (deposit case final pay?) ...[
                  _line(
                    pay.source?.title ?? S.payday.tr,
                    Money.piastres(pay.amount),
                  ),
                  Text(
                    pay.source == null
                        ? 'Deposited only when you save the plan'.tr
                        : 'Wallet balance stays unchanged'.tr,
                  ),
                ],
                TextButton.icon(
                  icon: const Icon(Icons.account_balance_wallet_outlined),
                  label: Text(
                    widget.wallet == null ? S.paid.tr : S.paidExisting.tr,
                  ),
                  onPressed: busy
                      ? null
                      : () async {
                          final picked = await Navigator.of(context)
                              .push<_Deposit>(
                                MaterialPageRoute(
                                  builder: (_) => _ChooseDeposit(
                                    period,
                                    wallet: widget.wallet,
                                  ),
                                ),
                              );
                          if (mounted && picked != null) {
                            setState(() {
                              deposit = picked;
                              sample.text = fieldAmount(picked.amount);
                            });
                          }
                        },
                ),
                if (deposit != null)
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => setState(() {
                            deposit = null;
                            sample.clear();
                          }),
                    child: Text('Plan before payday'.tr),
                  ),
              ],
            ),
          ),
        if (list == null) ...[
          Text(S.intro.tr),
          if ((ref.watch(_plans).value ?? []).any((p) => p.id != widget.draft))
            ExpansionTile(
              title: Text(S.copyMonth.tr),
              subtitle: Text(S.copyHint.tr),
              children: [
                for (final p
                    in ref.watch(_plans).value ?? <MonthlyPlanRecord>[])
                  if (p.id != widget.draft)
                    ListTile(
                      title: Text(
                        '${p.periodStart.dateLabel} – ${p.periodEnd.dateLabel}',
                      ),
                      subtitle: Text(p.status.tr),
                      onTap: () async {
                        if (busy) return;
                        setState(() => busy = true);
                        try {
                          final copied = await ref.read(_repo).rulesFor(p.id);
                          if (mounted) setState(() => rules = copied);
                        } on Exception {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(S.loadingError.tr)),
                            );
                          }
                        } finally {
                          if (mounted) setState(() => busy = false);
                        }
                      },
                    ),
              ],
            ),
          _StartOptions((items) => setState(() => rules = List.of(items))),
        ] else ...[
          Text(S.reviewHint.tr),
          if (list.isEmpty) Text(S.noBranches.tr),
          for (final (i, r) in list.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(r.name.branchLabel),
              subtitle: Text('${_kinds[r.kind]} · ${_ruleLabel(r)}'),
              leading: _symbol(context, r.icon, r.color),
              onTap: busy ? null : () => edit(i),
              trailing: IconButton(
                tooltip: S.removeLimit.tr,
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: busy
                    ? null
                    : () async {
                        if (await _confirm(context, S.removeQuestion.tr) &&
                            mounted) {
                          setState(() => list.removeAt(i));
                        }
                      },
              ),
            ),
          AppButton(
            label: S.newBranch.tr,
            leadingIcon: Icons.add,
            variant: AppButtonVariant.tonal,
            onPressed: busy ? null : () => edit(),
          ),
          if (list.isNotEmpty) ...[
            if (deposit == null)
              _number(S.previewIncome.tr, sample, () => setState(() {})),
            if (sample.text.isNotEmpty) _preview(list),
          ],
          AppButton(
            label: widget.template != null
                ? S.saveTemplate.tr
                : widget.draft == null
                ? S.newPlan.tr
                : 'Apply new split'.tr,
            isLoading: busy,
            onPressed: busy ? null : submit,
          ),
          if (widget.template == null)
            TextButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (await _confirm(context, S.chooseAgain.tr) &&
                          mounted) {
                        setState(() => rules = null);
                      }
                    },
              child: Text(S.restart.tr),
            ),
        ],
      ],
    ]);
  }

  Widget _preview(List<TemplateRule> list) {
    final amount = parseField(sample.text);
    if (amount == null) return Text(S.invalid.tr);
    final result = distributeIncome(
      advisory: true,
      income: Money.piastres(amount),
      rules: [
        for (final r in list)
          DistributionRule(branchId: r.name, mode: r.mode, value: r.value),
      ],
    );
    if (result is FailureResult<DistributionResult>) {
      return Text(_failure(result.failure));
    }
    final value = (result as Success<DistributionResult>).value;
    return AppCard(
      child: Column(
        children: [
          for (final r in list)
            Row(
              children: [
                _symbol(context, r.icon, r.color),
                Expanded(
                  child: value.pending && r.mode != LimitMode.fixed
                      ? Text('${r.name.branchLabel} · ${'Target pending'.tr}')
                      : _line(r.name.branchLabel, value.limits[r.name]!),
                ),
              ],
            ),
          if (value.pending)
            _shortfall(value.shortfall)
          else
            _line(S.unassigned.tr, value.unassigned),
        ],
      ),
    );
  }
}

class _RuleDialog extends ConsumerStatefulWidget {
  const _RuleDialog(this.rule);
  final TemplateRule? rule;
  @override
  ConsumerState<_RuleDialog> createState() => _RuleDialogState();
}

class _RuleDialogState extends ConsumerState<_RuleDialog> {
  late final name = TextEditingController(text: widget.rule?.name);
  late final amount = TextEditingController(
    text: widget.rule?.value == null ? '' : fieldAmount(widget.rule!.value!),
  );
  late var mode = widget.rule?.mode ?? LimitMode.percent;
  late String icon = widget.rule?.icon ?? 'wallet',
      color = widget.rule?.color ?? '#6B3FE7';
  late var kind = widget.rule?.kind ?? BranchKind.spend;
  String? error;
  @override
  void dispose() {
    name.dispose();
    amount.dispose();
    super.dispose();
  }

  void save() {
    final rule = TemplateRule(
      name.text.trim(),
      kind,
      mode,
      mode == LimitMode.remainder ? null : parseField(amount.text),
      sourceId: widget.rule?.kind == kind ? widget.rule?.sourceId : null,
      alertAtBp: widget.rule?.alertAtBp,
      linkedContainerId: widget.rule?.kind == kind
          ? widget.rule?.linkedContainerId
          : null,
      monthEndRule: widget.rule?.monthEndRule,
      schedule: widget.rule?.schedule ?? '[]',
      sumItems:
          widget.rule?.sumItems == true &&
          mode == LimitMode.fixed &&
          parseField(amount.text) == widget.rule?.value,
      icon: icon,
      color: color,
    );
    if (kind == BranchKind.save && rule.schedule != '[]') {
      setState(
        () => error = 'Scheduled branches cannot be savings branches.'.tr,
      );
      return;
    }
    if (!rule.valid) {
      setState(() => error = S.invalidRule.tr);
      return;
    }
    final old = widget.rule;
    if (old != null && old.sourceId != null && old.kind == kind) {
      Navigator.pop(context, rule);
      return;
    }
    final branches = ref.read(_branches).value ?? [];
    if (branches.any(
      (b) =>
          b.name.trim().toLowerCase() == rule.name.toLowerCase() &&
          b.kind != kind.sqlValue,
    )) {
      setState(() => error = S.existingType.tr);
      return;
    }
    Navigator.pop(context, rule);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(S.branch.tr),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              onChanged: (_) => setState(() {}),
              maxLength: 25,
              decoration: InputDecoration(labelText: S.name.tr),
            ),
            _select(S.kind.tr, kind, _kinds, (v) => setState(() => kind = v)),
            Text(S.ruleHint.tr),
            _select(S.value.tr, mode, _modes, (v) => setState(() => mode = v)),
            if (mode != LimitMode.remainder) _number(_modes[mode]!, amount),
            if (error != null) Text(error!),
            SizedBox(
              width: MediaQuery.sizeOf(context).width,
              child: IconColorPicker(
                iconKey: icon,
                colorHex: color,
                onIconChanged: (v) => setState(() => icon = v),
                onColorChanged: (v) => setState(() => color = v),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(S.cancel.tr),
        ),
        TextButton(onPressed: save, child: Text(S.save.tr)),
      ],
    );
  }
}
