// ignore_for_file: deprecated_member_use
part of 'plan_screens.dart';

class PlanSetupScreen extends ConsumerWidget {
  const PlanSetupScreen({super.key, this.planId});
  final String? planId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(_plans);
    final plan = _chosen(plans.value ?? [], planId);
    if (plan == null) {
      return plans.hasValue
          ? _page(S.setup, [_CreatePlan(date: ref.watch(_today))])
          : _waiting(plans.hasError);
    }
    final id = plan.id;
    final limits = ref.watch(_limits(id)),
        incomes = ref.watch(_incomes(id)),
        branches = ref.watch(_branches);
    if (!limits.hasValue || !incomes.hasValue || !branches.hasValue) {
      return _waiting(limits.hasError || incomes.hasError || branches.hasError);
    }
    final names = {
      for (final b in [
        ...branches.requireValue,
        ...?ref.watch(_archived).value,
      ])
        b.id: b.name,
    };
    final rows = limits.requireValue;
    final result = previewPlan(rows, incomes.requireValue);
    final preview = result is Success<DistributionResult> ? result.value : null;
    final editable = plan.status != 'closed';
    final available = branches.requireValue.where(
      (b) => !rows.any((r) => r.branchId == b.id),
    );
    return _page(S.setup, [
      Text('${plan.periodStart} – ${plan.periodEnd}'),
      if (plan.status == 'draft')
        AppButton(
          label: S.restart,
          variant: AppButtonVariant.tonal,
          onPressed: () =>
              _startPlan(context, DateTime.parse(plan.periodStart), draft: id),
        ),
      if (rows.isNotEmpty) _SaveTemplate(id),
      _line(S.income, Money.piastres(plan.totalIncome)),
      if (editable)
        AppButton(
          label: S.paid,
          onPressed: () => context.push('/plan/income/new?planId=$id'),
        ),
      for (final entry in incomes.requireValue)
        ListTile(
          title: MoneyText(money: Money.piastres(entry.amount)),
          subtitle: Text(names[entry.targetBranchId] ?? S.byPlan),
          trailing: editable
              ? IconButton(
                  tooltip: S.detachAction,
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () async {
                    if (await _confirm(context, S.detach) && context.mounted) {
                      final response = await ref
                          .read(planCommandsProvider)
                          .detachIncome(entry.id);
                      if (context.mounted) _ok(context, response);
                    }
                  },
                )
              : null,
        ),
      if (result is FailureResult<DistributionResult>)
        Text(_failure(result.failure)),
      if (preview != null) _line(S.unassigned, preview.unassigned),
      for (final row in rows)
        _LimitTile(
          row: row,
          name: names[row.branchId] ?? S.branch,
          editable: editable,
          result: result,
          total: Money.piastres(plan.totalIncome),
        ),
      if (editable && rows.isEmpty) const Text(S.noBranches),
      if (editable && available.isNotEmpty)
        _select(
          S.addExisting,
          '',
          {'': S.pick, for (final b in available) b.id: b.name},
          (key) async {
            if (key.isEmpty) return;
            final response = await ref
                .read(planCommandsProvider)
                .addBranch(id, key);
            if (context.mounted) _ok(context, response);
          },
        ),
      if (editable)
        AppButton(
          label: S.plannedBranch,
          variant: AppButtonVariant.tonal,
          onPressed: () async {
            final rule = await showDialog<TemplateRule>(
              context: context,
              builder: (_) => const _RuleDialog(null),
            );
            if (!context.mounted || rule == null) return;
            final result = await ref
                .read(planCommandsProvider)
                .addRule(id, rule);
            if (context.mounted) _ok(context, result);
          },
        ),
      if (plan.status == 'draft')
        AppButton(
          label: S.activate,
          onPressed: preview == null || rows.isEmpty
              ? null
              : () async {
                  final response = await ref
                      .read(planCommandsProvider)
                      .activate(id);
                  if (context.mounted && _ok(context, response)) {
                    context.go('/plan');
                  }
                },
        ),
      const _Templates(),
    ]);
  }
}

class _LimitTile extends ConsumerWidget {
  const _LimitTile({
    required this.row,
    required this.name,
    required this.editable,
    required this.result,
    required this.total,
  });
  final PlanBranchLimitRecord row;
  final String name;
  final bool editable;
  final Result<DistributionResult> result;
  final Money total;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = LimitMode.values.firstWhere(
      (v) => v.sqlValue == row.limitMode,
    );
    final value = row.limitValue;
    final description = mode == LimitMode.remainder
        ? S.remainder
        : mode == LimitMode.fixed && value == 0
        ? S.setAmount
        : '${fieldAmount(value!)} ${_modes[mode]}';
    final summary = result;
    final unassigned = summary is Success<DistributionResult>
        ? summary.value.unassigned
        : Money.zero;
    final failure = summary is FailureResult<DistributionResult>
        ? summary.failure
        : null;
    final over = failure is PlanOverAllocatedFailure
        ? failure.overage
        : Money.zero;
    Future<void> change(LimitMode mode, int? amount) async {
      final response = await ref
          .read(planCommandsProvider)
          .editLimit(row.planId, row.branchId, mode, amount);
      if (context.mounted) _ok(context, response);
    }

    return AppCard(
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(name),
            subtitle: Text(description),
            trailing: editable
                ? IconButton(
                    tooltip: S.editPeriod,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () async {
                      final updated = await showDialog<(LimitMode, int?)>(
                        context: context,
                        builder: (_) => _LimitDialog(
                          initial: mode,
                          raw: value,
                          total: total,
                        ),
                      );
                      if (updated != null && context.mounted) {
                        await change(updated.$1, updated.$2);
                      }
                    },
                  )
                : null,
          ),
          if (editable)
            TextButton.icon(
              icon: const Icon(Icons.remove_circle_outline),
              label: const Text(S.removeLimit),
              onPressed: () async {
                if (!await _confirm(context, S.removeQuestion) ||
                    !context.mounted) {
                  return;
                }
                final response = await ref
                    .read(planCommandsProvider)
                    .removeBranch(row.planId, row.branchId);
                if (!context.mounted) return;
                if (response is FailureResult<void> &&
                    response.failure is ConflictFailure) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text(S.cannotRemove)));
                } else {
                  _ok(context, response);
                }
              },
            ),
          if (summary is Success<DistributionResult>)
            _line(S.planned, summary.value.limits[row.branchId]!),
          if (editable && !unassigned.isZero)
            TextButton(
              onPressed: () => change(LimitMode.remainder, null),
              child: const Text(S.adjustRemainder),
            ),
          if (editable &&
              mode == LimitMode.fixed &&
              !over.isZero &&
              value! >= over.value)
            TextButton(
              onPressed: () => change(mode, value - over.value),
              child: const Text(S.even),
            ),
        ],
      ),
    );
  }
}

class _LimitDialog extends StatefulWidget {
  const _LimitDialog({
    required this.initial,
    required this.raw,
    required this.total,
  });
  final LimitMode initial;
  final int? raw;
  final Money total;
  @override
  State<_LimitDialog> createState() => _LimitDialogState();
}

class _LimitDialogState extends State<_LimitDialog> {
  late LimitMode mode = widget.initial;
  late final value = TextEditingController(text: fieldAmount(widget.raw ?? 0));
  @override
  void dispose() {
    value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text(S.adjust),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _select(
            S.value,
            mode,
            _modes,
            (m) => setState(() {
              if (mode != LimitMode.remainder &&
                  m != mode &&
                  m != LimitMode.remainder) {
                final amount = convertLimit(
                  parseField(value.text) ?? 0,
                  m,
                  widget.total,
                );
                value.text = amount == null ? '' : fieldAmount(amount);
              }
              mode = m;
            }),
          ),
          if (mode != LimitMode.remainder) _number(S.value, value),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text(S.cancel),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context, (
          mode,
          mode == LimitMode.remainder ? null : parseField(value.text),
        )),
        child: const Text(S.save),
      ),
    ],
  );
}
