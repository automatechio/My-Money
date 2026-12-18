// ignore_for_file: deprecated_member_use
part of 'plan_screens.dart';

final _pending = FutureProvider.autoDispose
    .family<List<Carry>, MonthlyPlanRecord>((ref, p) async {
      ref.watch(_limits(p.id));
      ref.watch(_plans);
      return ref.watch(_repo).pendingCarry(p);
    });

class PlanSetupScreen extends ConsumerWidget {
  const PlanSetupScreen({super.key, this.planId});
  final String? planId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(_plans);
    final plan = _chosen(plans.value ?? [], planId);
    if (plan == null) {
      return plans.hasValue
          ? _page(S.setup.tr, [_CreatePlan(date: ref.watch(_today))])
          : _waiting(plans.hasError);
    }
    final id = plan.id;
    final limits = ref.watch(_limits(id)),
        incomes = ref.watch(_incomes(id)),
        branches = ref.watch(_branches);
    if (!limits.hasValue || !incomes.hasValue || !branches.hasValue) {
      return _waiting(limits.hasError || incomes.hasError || branches.hasError);
    }
    final identities = {
      for (final b in [
        ...branches.requireValue,
        ...?ref.watch(_archived).value,
      ])
        b.id: b,
    };
    final rows = limits.requireValue;
    for (final l in rows) {
      final b = identities[l.branchId];
      if (b != null) {
        identities[l.branchId] = b.copyWith(
          name: l.name,
          icon: l.icon,
          color: l.color,
        );
      }
    }
    final result = previewPlan(
      rows,
      incomes.requireValue,
      advisory: plan.rulesVersion == 3,
    );
    final preview = result is Success<DistributionResult> ? result.value : null;
    final editable = plan.status != 'closed';
    final available = branches.requireValue.where(
      (b) => !rows.any((r) => r.branchId == b.id),
    );
    return _page(S.setup.tr, [
      Text('${plan.periodStart.dateLabel} – ${plan.periodEnd.dateLabel}'),
      if (plan.status == 'draft' &&
          plan.periodStart.compareTo(planDate(ref.watch(_today))) > 0)
        Text('${S.starts.tr} ${plan.periodStart.dateLabel}')
      else if (plan.status == 'draft')
        AppButton(
          label: S.activate.tr,
          onPressed: preview == null || rows.isEmpty
              ? null
              : () async {
                  final response = await ref
                      .read(planCommandsProvider)
                      .activate(id);
                  if (context.mounted && _ok(context, response)) {
                    ref.read(selectedPlanProvider.notifier).choose(id);
                    context.go('/plan');
                  }
                },
        ),
      if (editable && (plan.status == 'draft' || plan.rulesVersion == 3))
        AppButton(
          label: 'New split for this period'.tr,
          variant: AppButtonVariant.tonal,
          onPressed: () =>
              _startPlan(context, DateTime.parse(plan.periodStart), draft: id),
        ),
      if (rows.isNotEmpty) _SaveTemplate(id),
      _line(S.income.tr, Money.piastres(plan.totalIncome)),
      for (final l in rows)
        if (Carry.decode(l.carrySpec) case final carry?)
          _line(
            '${l.name.branchLabel} · ${'Carried in'.tr}',
            carry.amount(Money.piastres(plan.totalIncome)),
          ),
      if (plan.status == 'draft')
        for (final spec in ref.watch(_pending(plan)).value ?? <Carry>[]) ...[
          _line(
            '${'Pending carry'.tr} · ${identities[spec.branch]?.name.branchLabel ?? S.history.tr}',
            spec.amount(Money.piastres(plan.totalIncome)),
          ),
          _select(
            'Choose branch'.tr,
            '',
            {
              '': S.pick.tr,
              for (final l in rows)
                if (l.carrySpec == null) l.branchId: l.name.branchLabel,
            },
            (key) async {
              if (key.isEmpty ||
                  !await _confirm(context, 'Apply this carry once?'.tr) ||
                  !context.mounted) {
                return;
              }
              final response = await ref
                  .read(_repo)
                  .applyPending(id, spec, key);
              if (context.mounted) _ok(context, response);
            },
          ),
        ],
      if (editable)
        AppButton(
          label: S.paid.tr,
          onPressed: () => context.push('/plan/income/new?planId=$id'),
        ),
      for (final entry in incomes.requireValue)
        ListTile(
          title: MoneyText(money: Money.piastres(entry.amount)),
          subtitle: Text(
            identities[entry.targetBranchId]?.name.branchLabel ?? S.byPlan.tr,
          ),
          trailing: editable
              ? IconButton(
                  tooltip: S.detachAction.tr,
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () async {
                    if (await _confirm(context, S.detach.tr) &&
                        context.mounted) {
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
      if (preview != null)
        if (preview.pending)
          _shortfall(preview.shortfall)
        else
          _line(S.unassigned.tr, preview.unassigned),
      for (final row in rows) ...[
        _LimitTile(
          row: row,

          name: row.name.branchLabel,
          editable: editable,
          result: result,
          total: Money.piastres(plan.totalIncome),
        ),
        if ((plan.status != 'closed' || plan.rulesVersion >= 2) &&
            row.kind != 'save')
          _Installments(
            plan,
            row,
            ref
                .watch(_usage(plan.id))
                .value
                ?.where((r) => r.id == row.branchId)
                .firstOrNull
                ?.slot,
          ),
      ],
      if (editable && rows.isEmpty) Text(S.noBranches.tr),
      if (editable && available.isNotEmpty)
        _select(
          S.addExisting.tr,
          '',
          {'': S.pick.tr, for (final b in available) b.id: b.name.branchLabel},
          (key) async {
            if (key.isEmpty) return;
            final response = await ref
                .read(planCommandsProvider)
                .addBranch(id, key);
            if (context.mounted) _ok(context, response);
          },
          symbols: identities,
        ),
      if (editable)
        AppButton(
          label: S.plannedBranch.tr,
          variant: AppButtonVariant.tonal,
          onPressed: () => _addPeriodBranch(context, ref, id),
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
        ? S.remainder.tr
        : mode == LimitMode.fixed && value == 0
        ? S.setAmount.tr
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
            onTap: !editable
                ? null
                : () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => BranchEditorScreen(
                        branchId: row.branchId,
                        period: row,
                      ),
                    ),
                  ),
            leading: _symbol(context, row.icon, row.color),
            title: Text(name),
            subtitle: Text(
              editable ? '$description · ${S.periodOptions.tr}' : description,
            ),
            trailing: editable && row.sumItems == 0
                ? IconButton(
                    tooltip: S.editPeriod.tr,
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
              label: Text(S.removeLimit.tr),
              onPressed: () async {
                if (!await _confirm(context, S.removeQuestion.tr) ||
                    !context.mounted) {
                  return;
                }
                final response = await ref
                    .read(planCommandsProvider)
                    .removeBranch(row.planId, row.branchId);
                if (!context.mounted) return;
                if (response is FailureResult<void> &&
                    response.failure is ConflictFailure) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(S.cannotRemove.tr)));
                } else {
                  _ok(context, response);
                }
              },
            ),
          if (summary is Success<DistributionResult>)
            if (summary.value.pending && mode != LimitMode.fixed)
              Text('Target pending'.tr)
            else
              _line(S.planned.tr, summary.value.limits[row.branchId]!),
          if (editable &&
              unassigned.value > 0 &&
              summary is Success<DistributionResult> &&
              !summary.value.pending)
            TextButton(
              onPressed: () => change(LimitMode.remainder, null),
              child: Text(S.adjustRemainder.tr),
            ),
          if (editable &&
              mode == LimitMode.fixed &&
              !over.isZero &&
              value! >= over.value)
            TextButton(
              onPressed: () => change(mode, value - over.value),
              child: Text(S.even.tr),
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
    title: Text(S.adjust.tr),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _select(
            S.value.tr,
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
          if (mode != LimitMode.remainder) _number(S.value.tr, value),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(S.cancel.tr),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context, (
          mode,
          mode == LimitMode.remainder ? null : parseField(value.text),
        )),
        child: Text(S.save.tr),
      ),
    ],
  );
}

Future<void> _addPeriodBranch(
  BuildContext context,
  WidgetRef ref,
  String id,
) async {
  final rule = await showDialog<TemplateRule>(
    context: context,
    builder: (_) => const _RuleDialog(null),
  );
  if (!context.mounted || rule == null) return;
  final result = await ref.read(planCommandsProvider).addRule(id, rule);
  if (context.mounted) _ok(context, result);
}
