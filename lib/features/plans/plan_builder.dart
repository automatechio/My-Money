part of 'plan_screens.dart';

Future<void> _startPlan(
  BuildContext context,
  DateTime date, {
  String? draft,
}) async {
  final id = await Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => _PlanBuilder(date: date, draft: draft),
      fullscreenDialog: true,
    ),
  );
  if (id != null && draft == null && context.mounted) {
    await context.push<void>('/plan/setup?planId=$id');
  }
}

class _PlanBuilder extends ConsumerStatefulWidget {
  const _PlanBuilder({required this.date, this.draft});
  final DateTime date;
  final String? draft;
  @override
  ConsumerState<_PlanBuilder> createState() => _PlanBuilderState();
}

class _PlanBuilderState extends ConsumerState<_PlanBuilder> {
  List<TemplateRule>? rules;
  final sample = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    sample.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    final selected = List<TemplateRule>.of(rules!);
    final draft = widget.draft;
    if (draft != null && !await _confirm(context, S.replaceDraft.tr)) return;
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
      final result = await commands.create(widget.date, rules: selected);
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
      widget.date,
      settings.requireValue.monthStartDay,
    );
    final list = rules;
    final title = list == null ? S.chooseStart.tr : S.customize.tr;
    return _page(title, [
      Text('${planDate(period.start)} – ${planDate(period.end)}'),
      if (list == null) ...[
        Text(S.intro.tr),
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
          _number(S.previewIncome.tr, sample, () => setState(() {})),
          if (sample.text.isNotEmpty) _preview(list),
        ],
        AppButton(
          label: widget.draft == null ? S.newPlan.tr : S.apply.tr,
          isLoading: busy,
          onPressed: busy ? null : submit,
        ),
        TextButton(
          onPressed: busy
              ? null
              : () async {
                  if (await _confirm(context, S.chooseAgain.tr) && mounted) {
                    setState(() => rules = null);
                  }
                },
          child: Text(S.restart.tr),
        ),
      ],
    ]);
  }

  Widget _preview(List<TemplateRule> list) {
    final amount = parseField(sample.text);
    if (amount == null) return Text(S.invalid.tr);
    final result = distributeIncome(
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
                  child: _line(r.name.branchLabel, value.limits[r.name]!),
                ),
              ],
            ),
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
      icon: icon,
      color: color,
    );
    if (!rule.valid) {
      setState(() => error = S.invalidRule.tr);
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
    final existing = branches
        .where((b) => b.name.trim().toLowerCase() == rule.name.toLowerCase())
        .firstOrNull;
    Navigator.pop(
      context,
      existing == null
          ? rule
          : TemplateRule(
              rule.name,
              rule.kind,
              rule.mode,
              rule.value,
              icon: existing.icon,
              color: existing.color,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final existing = (ref.watch(_branches).value ?? <BranchRecord>[])
        .where(
          (b) => b.name.trim().toLowerCase() == name.text.trim().toLowerCase(),
        )
        .firstOrNull;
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
            if (existing != null)
              ListTile(
                leading: _symbol(context, existing.icon, existing.color),
                title: Text(S.branchLibrary.tr),
                onTap: () => context.push('/plan/branch/${existing.id}/edit'),
              )
            else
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
