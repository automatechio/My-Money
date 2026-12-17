// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/strings/transfer_strings.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/transfer_repository.dart';
import 'package:rasid/features/containers/presentation/container_form_controller.dart';
import 'package:rasid/features/entries/coverage_dialog.dart';
import 'package:rasid/features/home/presentation/home_controller.dart';
import 'package:rasid/features/transfers/transfer_controller.dart';
import 'package:rasid/shared/presentation/widgets/amount_keypad.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';

class TransferScreen extends ConsumerWidget {
  const TransferScreen({
    this.sourceId,
    this.groupId,
    this.archiveSource = false,
    super.key,
  });
  final String? sourceId, groupId;
  final bool archiveSource;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallets = ref.watch(homeContainersProvider);
    final initial = groupId == null
        ? null
        : ref.watch(transferDraftProvider(groupId!));
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.transfer.tr)),
      body: SafeArea(
        child: Builder(
          builder: (context) {
            if (wallets.hasError ||
                initial?.hasError == true ||
                initial?.value is FailureResult<TransferDraft>) {
              return Center(child: Text(AppStrings.containerLoadError.tr));
            }
            if (wallets.isLoading || initial?.isLoading == true) {
              return const Center(child: CircularProgressIndicator());
            }
            final active = wallets.requireValue;
            if (active.length < 2) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(TransferStrings.missing.tr),
                    AppButton(
                      label: AppStrings.createContainer.tr,
                      onPressed: () => context.push('/home/containers/new'),
                    ),
                  ],
                ),
              );
            }
            final draft = (initial?.value as Success<TransferDraft>?)?.value;
            final from = draft?.from ?? sourceId ?? active.first.id;
            if (!active.any((w) => w.id == from) ||
                (draft != null && !active.any((w) => w.id == draft.to))) {
              return Center(child: Text(TransferStrings.missing.tr));
            }
            return _Form(
              wallets: active,
              from: from,
              groupId: groupId,
              draft: draft,
              archive: archiveSource,
            );
          },
        ),
      ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({
    required this.wallets,
    required this.from,
    required this.groupId,
    required this.draft,
    required this.archive,
  });
  final List<MoneyContainer> wallets;
  final String from;
  final String? groupId;
  final TransferDraft? draft;
  final bool archive;
  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late String from = widget.from,
      to =
          widget.draft?.to ?? widget.wallets.firstWhere((w) => w.id != from).id;
  late Money amount =
      widget.draft?.amount ?? (widget.archive ? source.balance : Money.zero);
  late String? tag = widget.draft?.savingsId;
  late DateTime date =
      widget.draft?.date.toLocal() ?? const SystemAppClock().nowLocal();
  late final fee = TextEditingController(
    text: widget.draft == null ? '' : formatContainerOpening(widget.draft!.fee),
  );
  late final note = TextEditingController(text: widget.draft?.note);
  String? error;
  int swaps = 0;
  MoneyContainer get source => widget.wallets.firstWhere((w) => w.id == from);
  @override
  void dispose() {
    fee.dispose();
    note.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final day = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(date),
    );
    if (time != null && mounted) {
      setState(
        () => date = DateTime(
          day.year,
          day.month,
          day.day,
          time.hour,
          time.minute,
        ),
      );
    }
  }

  Future<void> submit({bool delete = false}) async {
    if (delete) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(TransferStrings.confirm.tr),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(TransferStrings.cancel.tr),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(TransferStrings.remove.tr),
            ),
          ],
        ),
      );
      if (!mounted || yes != true) return;
    }
    final parsed = Money.parse(
      fee.text.isEmpty ? '0' : Language.input(fee.text),
    );
    if (parsed is! Success<Money> && !delete) {
      setState(() => error = TransferStrings.invalidFee.tr);
      return;
    }
    final currency = source.details.currency;
    Allocation? choice;
    if (!delete &&
        currency == 'EGP' &&
        parsed is Success<Money> &&
        parsed.value.value > 0) {
      choice = await chooseCoverage(
        context,
        ref,
        amount: parsed.value,
        date: date,
        fee: true,
        editing: widget.groupId,
      );
      if (!mounted || choice == null) return;
    }
    final draft = TransferDraft(
      feeBranch: choice?.branch,
      revision: choice?.revision,
      coverage: choice?.donors ?? const {},
      from: from,
      to: to,
      amount: amount,
      date: date,
      fee: parsed is Success<Money> ? parsed.value : Money.zero,
      note: note.text.trim(),
      savingsId: tag,
    );
    final failed = await ref
        .read(transferControllerProvider.notifier)
        .submit(
          draft,
          groupId: widget.groupId,
          archive: widget.archive,
          delete: delete,
        );
    if (!mounted) return;
    if (failed != null) {
      setState(() => error = transferError(failed, currency));
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  Widget picker(bool isFrom) => DropdownButtonFormField<String>(
    key: ValueKey((isFrom, isFrom ? from : to)),
    initialValue: isFrom ? from : to,
    isExpanded: true,
    decoration: InputDecoration(
      labelText: isFrom ? TransferStrings.from.tr : TransferStrings.to.tr,
    ),
    items: [
      for (final wallet in widget.wallets)
        DropdownMenuItem(value: wallet.id, child: Text(wallet.details.name)),
    ],
    onChanged: isFrom && widget.archive
        ? null
        : (id) => setState(() {
            if (isFrom) {
              from = id!;
            } else {
              to = id!;
              tag = null;
            }
          }),
  );
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final busy = ref.watch(transferControllerProvider).isLoading;
    final tags = ref.watch(savingsProvider(to)).value ?? {};
    if (!widget.wallets.any((w) => w.id == from) ||
        !widget.wallets.any((w) => w.id == to)) {
      return Center(child: Text(TransferStrings.missing.tr));
    }
    return AbsorbPointer(
      absorbing: busy,
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.all(t.space.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            picker(true),
            if (!widget.archive)
              Center(
                child: AnimatedRotation(
                  turns: swaps / 2,
                  duration: MotionConfig.of(context).duration(t.motion.medium),
                  child: AppIconButton(
                    icon: Icons.swap_vert,
                    label: TransferStrings.swap.tr,
                    onPressed: () => setState(() {
                      final old = from;
                      from = to;
                      to = old;
                      tag = null;
                      swaps++;
                    }),
                  ),
                ),
              )
            else
              SizedBox(height: t.space.md),
            picker(false),
            SizedBox(height: t.space.md),
            AmountKeypad(
              initial: amount,
              currencyCode: source.details.currency,
              onChanged: (value) => amount = value,
            ),
            if (!widget.archive)
              TextField(
                controller: fee,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: TransferStrings.fee.tr),
              ),
            if (tags.isNotEmpty)
              DropdownButtonFormField<String>(
                key: ValueKey(to),
                initialValue: tags.containsKey(tag) ? tag : null,
                decoration: InputDecoration(labelText: TransferStrings.tag.tr),
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text(TransferStrings.none.tr),
                  ),
                  for (final e in tags.entries)
                    DropdownMenuItem(value: e.key, child: Text(e.value)),
                ],
                onChanged: (v) => tag = v == '' ? null : v,
              ),
            ListTile(
              leading: const Icon(Icons.event),
              title: Text(DateFormat.yMMMd().add_jm().format(date)),
              onTap: pickDate,
            ),
            AppTextField(label: TransferStrings.note.tr, controller: note),
            SizedBox(height: t.space.md),
            if (error != null)
              Text(error!, style: t.text.bodyM.copyWith(color: t.color.error)),
            AppButton(
              label: widget.archive
                  ? TransferStrings.archive.tr
                  : AppStrings.save.tr,
              onPressed: submit,
              isLoading: busy,
            ),
            if (widget.groupId != null)
              TextButton(
                onPressed: () => submit(delete: true),
                child: Text(TransferStrings.remove.tr),
              ),
            SizedBox(height: t.space.xxl),
          ],
        ),
      ),
    );
  }
}
