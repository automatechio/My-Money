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
    if (draft != null && !await _confirm(context, S.replaceDraft)) return;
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
          .showSnackBar(const SnackBar(content: Text(S.cannotRemove)));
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
          ? S.tooMany
          : S.invalidRule;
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
    final title = list == null ? S.chooseStart : S.customize;
    return _page(title, [
      Text('${planDate(period.start)} – ${planDate(period.end)}'),
      if (list == null) ...[
        const Text(S.intro),
        _StartOptions((items) => setState(() => rules = List.of(items))),
      ] else ...[
        const Text(S.reviewHint),
        if (list.isEmpty) const Text(S.noBranches),
        for (final (i, r) in list.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(r.name),
            subtitle: Text('${_kinds[r.kind]} · ${_ruleLabel(r)}'),
            leading: const Icon(Icons.edit_outlined),
            onTap: busy ? null : () => edit(i),
            trailing: IconButton(
              tooltip: S.removeLimit,
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: busy
                  ? null
                  : () async {
                      if (await _confirm(context, S.removeQuestion) &&
                          mounted) {
                        setState(() => list.removeAt(i));
                      }
                    },
            ),
          ),
        AppButton(
          label: S.newBranch,
          leadingIcon: Icons.add,
          variant: AppButtonVariant.tonal,
          onPressed: busy ? null : () => edit(),
        ),
        if (list.isNotEmpty) ...[
          _number(S.previewIncome, sample, () => setState(() {})),
          if (sample.text.isNotEmpty) _preview(list),
        ],
        AppButton(
          label: widget.draft == null ? S.newPlan : S.apply,
          isLoading: busy,
          onPressed: busy ? null : submit,
        ),
        TextButton(
          onPressed: busy
              ? null
              : () async {
                  if (await _confirm(context, S.chooseAgain) && mounted) {
                    setState(() => rules = null);
                  }
                },
          child: const Text(S.restart),
        ),
      ],
    ]);
  }

  Widget _preview(List<TemplateRule> list) {
    final amount = parseField(sample.text);
    if (amount == null) return const Text(S.invalid);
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
          for (final e in value.limits.entries) _line(e.key, e.value),
          _line(S.unassigned, value.unassigned),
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
    );
    if (!rule.valid) {
      setState(() => error = S.invalidRule);
      return;
    }
    final branches = ref.read(_branches).value ?? [];
    if (branches.any(
      (b) =>
          b.name.trim().toLowerCase() == rule.name.toLowerCase() &&
          b.kind != kind.sqlValue,
    )) {
      setState(() => error = S.existingType);
      return;
    }
    Navigator.pop(context, rule);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(_branches);
    return AlertDialog(
      title: const Text(S.branch),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              maxLength: 25,
              decoration: const InputDecoration(labelText: S.name),
            ),
            _select(S.kind, kind, _kinds, (v) => setState(() => kind = v)),
            const Text(S.ruleHint),
            _select(S.value, mode, _modes, (v) => setState(() => mode = v)),
            if (mode != LimitMode.remainder) _number(_modes[mode]!, amount),
            if (error != null) Text(error!),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(S.cancel),
        ),
        TextButton(onPressed: save, child: const Text(S.save)),
      ],
    );
  }
}
