// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/ledger_strings.dart';
import 'package:rasid/data/repositories/activity_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/entries/entry_form.dart';
import 'package:rasid/features/entries/ledger_controller.dart';
import 'package:rasid/shared/presentation/widgets/app_overlays.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

String entryLabel(EntryKind kind) => switch (kind) {
  EntryKind.opening => AppStrings.openingBalance,
  EntryKind.income => AppStrings.income,
  EntryKind.purchase => AppStrings.purchase,
  EntryKind.fee => LedgerStrings.fee,
  EntryKind.adjustment => LedgerStrings.adjustment,
  EntryKind.transferIn => LedgerStrings.movementIn,
  EntryKind.transferOut => LedgerStrings.movementOut,
};
void _failure(ScaffoldMessengerState messenger) {
  if (messenger.mounted) {
    messenger.showSnackBar(const SnackBar(content: Text(LedgerStrings.failed)));
  }
}

class EntryDetail extends ConsumerWidget {
  const EntryDetail({required this.id, super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(detailProvider(id));
    return AppScaffold(
      title: LedgerStrings.details,
      children: [
        data.when(
          loading: () => const LoadingSkeleton(shape: SkeletonShape.row),
          error: (_, _) => ErrorState(
            message: LedgerStrings.loadError,
            retryLabel: AppStrings.retry,
            onRetry: () => ref.invalidate(detailProvider(id)),
          ),
          data: (item) => item == null
              ? const Text(AppStrings.notFound)
              : details(context, ref, item),
        ),
      ],
    );
  }

  Widget details(BuildContext context, WidgetRef ref, ActivityItem row) {
    final e = row.entry;
    final date = e.occurredAt.toLocal();
    final canEdit =
        (e.kind == EntryKind.income || e.kind == EntryKind.purchase) &&
        e.planIncomeId == null &&
        e.reconciliationId == null &&
        e.transferGroupId == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          title: Text(e.title),
          subtitle: Text(
            [
              entryLabel(e.kind),
              row.wallet,
              ?row.category,
              ?row.branch,
            ].join(' · '),
          ),
        ),
        MoneyText(money: e.amount, currencyCode: row.currency, showSign: true),
        Text(
          '${MaterialLocalizations.of(context).formatFullDate(date)} · ${TimeOfDay.fromDateTime(date).format(context)}',
        ),
        if (e.note != null) Text(e.note!),
        if (!row.archived && e.transferGroupId != null)
          TextButton(
            onPressed: () =>
                context.push('/transfer?groupId=${e.transferGroupId}'),
            child: const Text(AppStrings.transfer),
          ),
        if (!row.archived && canEdit) ...[
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<bool>(builder: (_) => EntryForm(entry: e)),
            ),
            child: const Text(LedgerStrings.edit),
          ),
          TextButton(
            onPressed: () => remove(context, ref),
            child: const Text(LedgerStrings.remove),
          ),
        ],
      ],
    );
  }

  Future<void> remove(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(ledgerActions);
    if (!await actions.remove(id)) {
      _failure(messenger);
      return;
    }
    if (context.mounted) context.pop();
    if (!messenger.mounted) return;
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: const Text(LedgerStrings.deleted),
        duration: const Duration(seconds: 5),
        persist: false,
        action: SnackBarAction(
          label: LedgerStrings.undo,
          onPressed: () async {
            if (!await actions.undo(id)) _failure(messenger);
          },
        ),
      ),
    );
  }
}

Future<void> archiveContainer(
  BuildContext context,
  WidgetRef ref,
  MoneyContainer wallet,
) async {
  final retain = !wallet.balance.isZero;
  final choice = await showDialog<bool>(
    context: context,
    builder: (ctx) => AppDialog(
      title: LedgerStrings.archive,
      body: Text(
        retain ? LedgerStrings.archiveWarning : LedgerStrings.archiveConfirm,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text(LedgerStrings.cancel),
        ),
        if (retain)
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(LedgerStrings.transferBalance),
          ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            retain ? LedgerStrings.archiveAnyway : LedgerStrings.archive,
          ),
        ),
      ],
    ),
  );
  if (!context.mounted || choice == null) return;
  if (!choice) {
    await context.push('/transfer?sourceId=${wallet.id}&archive=1');
    return;
  }
  final ok = await ref.read(ledgerActions).archive(wallet.id, retain: retain);
  if (!context.mounted) return;
  if (ok) {
    context.pop();
  } else {
    _failure(ScaffoldMessenger.of(context));
  }
}

class ArchivedContainers extends ConsumerWidget {
  const ArchivedContainers({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(archivedProvider);
    return AppScaffold(
      title: AppStrings.archivedContainers,
      children: data.when(
        loading: () => [const LoadingSkeleton(shape: SkeletonShape.row)],
        error: (_, _) => [
          ErrorState(
            message: LedgerStrings.loadError,
            retryLabel: AppStrings.retry,
            onRetry: () => ref.invalidate(archivedProvider),
          ),
        ],
        data: (rows) => [
          if (rows.isEmpty) const Text(LedgerStrings.archived),
          for (final e in rows.entries)
            ListTile(
              title: Text(e.value),
              onTap: () => context.push('/home/container/${e.key}'),
              trailing: TextButton(
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  if (!await ref.read(ledgerActions).restore(e.key)) {
                    _failure(messenger);
                  }
                },
                child: const Text(LedgerStrings.restore),
              ),
            ),
        ],
      ),
    );
  }
}
