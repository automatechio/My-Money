// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/ledger_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/data/repositories/activity_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/features/entries/entry_form.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';

final _periods = StreamProvider.autoDispose(
  (ref) => PlanRepository(ref.watch(appDatabaseProvider)).watchPlans(),
);

class IncomePeriodPicker extends ConsumerWidget {
  const IncomePeriodPicker({
    super.key,
    required this.date,
    required this.value,
    required this.onChanged,
  });
  final DateTime date;
  final String? value;
  final ValueChanged<String?> onChanged;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = planDate(date.toLocal());
    final periods = ref.watch(_periods).value ?? [];
    final options = {
      for (final p in periods)
        if (p.status != 'closed' &&
            day.compareTo(planDate(previousStart(p))) >= 0 &&
            day.compareTo(p.periodEnd) <= 0)
          p.id: p,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Use as income without another deposit'.tr,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final id in <String?>[null, ...options.keys])
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              id == value
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
            ),
            selected: id == value,
            title: Text(
              id == null
                  ? 'Wallet only'.tr
                  : '${options[id]!.periodStart.dateLabel} – ${options[id]!.periodEnd.dateLabel}',
            ),
            subtitle: id == null ? null : Text(options[id]!.status.tr),
            onTap: () => onChanged(id),
          ),
        if (options.isEmpty) Text('No eligible open plan for this date.'.tr),
      ],
    );
  }
}

void _message(BuildContext context, bool ok) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        ok
            ? 'Changes saved'.tr
            : 'Nothing changed. Check the period, branches and balances.'.tr,
      ),
    ),
  );
}

Future<bool> _confirm(BuildContext context, String title, Widget body) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: body,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(LedgerStrings.cancel.tr),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(LedgerStrings.apply.tr),
          ),
        ],
      ),
    ) ??
    false;

class LedgerImpact extends ConsumerWidget {
  const LedgerImpact(this.row, {super.key});
  final ActivityItem row;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = PlanRepository(ref.watch(appDatabaseProvider));
    final e = row.entry;
    final sp = Theme.of(context).extension<AppTokens>()!.space;
    final expense = e.kind == EntryKind.purchase || e.kind == EntryKind.fee;
    final source =
        e.kind == EntryKind.income ||
        (e.kind == EntryKind.adjustment && e.amount.value > 0);
    final included = expense || e.planIncomeId != null;
    final closed = row.status == 'closed';
    final reconciled = e.reconciliationId != null;
    final locked = row.archived || closed;
    Future<void> apply(Future<Result<void>> action) async {
      final result = await action;
      if (context.mounted) _message(context, result is Success<void>);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: sp.sm,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: sp.sm,
            children: [
              Text(
                'Financial impact'.tr,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text('${LedgerStrings.container.tr} · ${row.wallet}'),
              Text(
                included && row.planId != null
                    ? '${'Plan'.tr} · ${row.period!.dateLabel} – ${row.endDate!.dateLabel}'
                    : 'Outside the plan'.tr,
              ),
              if (expense)
                Text(
                  '${LedgerStrings.branch.tr} · ${row.branch?.branchLabel ?? 'Unclassified'.tr}',
                ),
              if (locked)
                Text(
                  (row.archived
                          ? 'Restore the wallet before editing.'
                          : 'Closed period. This history is read-only.')
                      .tr,
                ),
              if (!locked && reconciled)
                Text(
                  'The checked balance stays on record. Correct it with a new balance check.'
                      .tr,
                ),
              if (!locked && e.transferGroupId != null)
                Text('Edit both sides and fees together.'.tr),
            ],
          ),
        ),
        if (!locked) ...[
          if (expense && e.branchId == null && row.status == 'active')
            FilledButton.icon(
              icon: const Icon(Icons.account_tree_outlined),
              onPressed: () => assignSelection(context, ref, [row]),
              label: Text('Assign branch'.tr),
            ),
          if (e.kind == EntryKind.opening)
            OutlinedButton(
              onPressed: () =>
                  context.push('/home/containers/${e.containerId}/edit'),
              child: Text('Edit opening balance'.tr),
            ),
          if (reconciled)
            OutlinedButton(
              onPressed: () =>
                  context.push('/home/container/${e.containerId}/rebalance'),
              child: Text('New balance check'.tr),
            ),
          if (e.planIncomeId != null && e.kind == EntryKind.income)
            FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<bool>(
                  builder: (_) => EntryForm(
                    entry: e,
                    onSave: (d) => repo.reviseIncome(e, draft: d),
                  ),
                ),
              ),
              child: Text(LedgerStrings.edit.tr),
            ),
          if (source && row.currency == 'EGP')
            OutlinedButton(
              onPressed: () async {
                String? selected = row.planId;
                if (await _confirm(
                      context,
                      'Budget period'.tr,
                      StatefulBuilder(
                        builder: (_, set) => IncomePeriodPicker(
                          date: e.occurredAt,
                          value: selected,
                          onChanged: (v) => set(() => selected = v),
                        ),
                      ),
                    ) &&
                    selected != row.planId &&
                    context.mounted) {
                  await apply(repo.chooseIncomePeriod(e, selected));
                }
              },
              child: Text(
                (row.planId == null
                        ? 'Link to a plan'
                        : 'Change or unlink period')
                    .tr,
              ),
            ),
          if (reconciled && e.amount.isNegative && row.currency == 'EGP') ...[
            FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<bool>(
                  builder: (_) => EntryForm(
                    entry: e,
                    onSave: (d) => repo.classifyDifference(e, d),
                  ),
                ),
              ),
              child: Text(
                (expense ? 'Edit purchase and branch' : 'Count as a purchase')
                    .tr,
              ),
            ),
            if (expense)
              OutlinedButton(
                onPressed: () async {
                  if (await _confirm(
                        context,
                        'Exclude from plan'.tr,
                        Text(
                          'This clears the branch, item and coverage. The wallet balance stays the same.'
                              .tr,
                        ),
                      ) &&
                      context.mounted) {
                    await apply(repo.classifyDifference(e, null));
                  }
                },
                child: Text('Exclude from plan'.tr),
              ),
          ],
          if (e.transferGroupId == null &&
              (reconciled ||
                  e.kind == EntryKind.opening ||
                  e.planIncomeId != null ||
                  expense))
            TextButton.icon(
              icon: const Icon(Icons.edit_note),
              label: Text('Edit title and note'.tr),
              onPressed: () async {
                String title = e.title, note = e.note ?? '';
                if (await _confirm(
                      context,
                      'Edit title and note'.tr,
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextFormField(
                            initialValue: title,
                            maxLength: 100,
                            decoration: InputDecoration(
                              labelText: LedgerStrings.title.tr,
                            ),
                            onChanged: (v) => title = v,
                          ),
                          TextFormField(
                            initialValue: note,
                            maxLength: 500,
                            maxLines: 3,
                            decoration: InputDecoration(
                              labelText: LedgerStrings.note.tr,
                            ),
                            onChanged: (v) => note = v,
                          ),
                        ],
                      ),
                    ) &&
                    context.mounted) {
                  await apply(
                    repo.describeEntry(
                      e,
                      title,
                      note.trim().isEmpty ? null : note.trim(),
                    ),
                  );
                }
              },
            ),
        ],
      ],
    );
  }
}

Future<bool> assignSelection(
  BuildContext context,
  WidgetRef ref,
  List<ActivityItem> rows,
) async {
  final repo = PlanRepository(ref.read(appDatabaseProvider));
  final periods = rows.map((r) => r.planId!).toSet();
  final Map<String, String> options;
  try {
    options = await repo.sharedExpenseBranches(periods);
  } on Exception {
    if (context.mounted) _message(context, false);
    return false;
  }
  if (!context.mounted) return false;
  final branch = await showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: Text(
              '${'Assign branch'.tr} · ${Language.digits(rows.length.toString())}',
            ),
            subtitle: Text(
              (options.isEmpty
                      ? 'No common branch. Select one period.'
                      : 'Wallet balances stay the same.')
                  .tr,
            ),
          ),
          for (final item in options.entries)
            ListTile(
              title: Text(item.value.branchLabel),
              onTap: () => Navigator.pop(ctx, item.key),
            ),
        ],
      ),
    ),
  );
  if (branch == null || !context.mounted) return false;
  final result = await repo.assignExpenses([
    for (final row in rows) row.entry,
  ], branch);
  if (context.mounted) _message(context, result is Success<void>);
  return result is Success<void>;
}
