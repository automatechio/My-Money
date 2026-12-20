// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/ledger_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/data/repositories/activity_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/entries/entry_form.dart';
import 'package:rasid/features/entries/ledger_changes.dart';
import 'package:rasid/features/entries/ledger_controller.dart';
import 'package:rasid/shared/presentation/widgets/app_overlays.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

String ledgerTitle(EntryKind kind, String title) {
  if (kind == EntryKind.opening ||
      kind == EntryKind.fee ||
      kind == EntryKind.adjustment) {
    return title.tr;
  }
  if (kind == EntryKind.transferIn || kind == EntryKind.transferOut) {
    final prefix = kind == EntryKind.transferIn
        ? 'Transfer from'
        : 'Transfer to';
    if (title.startsWith('$prefix ')) {
      return prefix.tr + title.substring(prefix.length);
    }
  }
  return title;
}

String entryLabel(EntryKind kind) => switch (kind) {
  EntryKind.opening => AppStrings.openingBalance.tr,
  EntryKind.income => AppStrings.income.tr,
  EntryKind.purchase => AppStrings.purchase.tr,
  EntryKind.fee => LedgerStrings.fee.tr,
  EntryKind.adjustment => LedgerStrings.adjustment.tr,
  EntryKind.transferIn => LedgerStrings.movementIn.tr,
  EntryKind.transferOut => LedgerStrings.movementOut.tr,
};
void _failure(ScaffoldMessengerState messenger) {
  if (messenger.mounted) {
    messenger.showSnackBar(SnackBar(content: Text(LedgerStrings.failed.tr)));
  }
}

class EntryDetail extends ConsumerWidget {
  const EntryDetail({required this.id, super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(detailProvider(id));
    return AppScaffold(
      title: LedgerStrings.details.tr,
      children: [
        data.when(
          loading: () => const LoadingSkeleton(shape: SkeletonShape.row),
          error: (_, _) => ErrorState(
            message: LedgerStrings.loadError.tr,
            retryLabel: AppStrings.retry.tr,
            onRetry: () => ref.invalidate(detailProvider(id)),
          ),
          data: (item) => item == null
              ? Text(AppStrings.notFound.tr)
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
          title: Text(ledgerTitle(e.kind, e.title)),
          subtitle: Text(
            [
              entryLabel(e.kind),
              row.wallet,

              ?row.branch?.branchLabel,
            ].join(' · '),
          ),
        ),
        MoneyText(money: e.amount, currencyCode: row.currency, showSign: true),
        Text(
          '${MaterialLocalizations.of(context).formatFullDate(date)} · ${TimeOfDay.fromDateTime(date).format(context)}',
        ),
        if (e.note != null) Text(e.note!),
        LedgerImpact(row),
        if (!row.archived &&
            row.status != 'closed' &&
            e.transferGroupId != null)
          TextButton(
            onPressed: () =>
                context.push('/transfer?groupId=${e.transferGroupId}'),
            child: Text(AppStrings.transfer.tr),
          ),
        if (!row.archived && row.status != 'closed' && canEdit) ...[
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<bool>(builder: (_) => EntryForm(entry: e)),
            ),
            child: Text(LedgerStrings.edit.tr),
          ),
          TextButton(
            onPressed: () => remove(context, ref),
            child: Text(LedgerStrings.remove.tr),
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
        content: Text(LedgerStrings.deleted.tr),
        duration: const Duration(seconds: 5),
        persist: false,
        action: SnackBarAction(
          label: LedgerStrings.undo.tr,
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
      title: LedgerStrings.archive.tr,
      body: Text(
        retain
            ? LedgerStrings.archiveWarning.tr
            : LedgerStrings.archiveConfirm.tr,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(LedgerStrings.cancel.tr),
        ),
        if (retain)
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(LedgerStrings.transferBalance.tr),
          ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            retain ? LedgerStrings.archiveAnyway.tr : LedgerStrings.archive.tr,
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
      title: AppStrings.archivedContainers.tr,
      children: data.when(
        loading: () => [const LoadingSkeleton(shape: SkeletonShape.row)],
        error: (_, _) => [
          ErrorState(
            message: LedgerStrings.loadError.tr,
            retryLabel: AppStrings.retry.tr,
            onRetry: () => ref.invalidate(archivedProvider),
          ),
        ],
        data: (rows) => [
          if (rows.isEmpty) Text(LedgerStrings.archived.tr),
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
                child: Text(LedgerStrings.restore.tr),
              ),
            ),
        ],
      ),
    );
  }
}
