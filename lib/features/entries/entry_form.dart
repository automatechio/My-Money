// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/application/providers/entry_budget_provider.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/formatting/money_formatter.dart';
import 'package:rasid/core/icons/icon_palette.dart';
import 'package:rasid/core/icons/icon_registry.dart';
import 'package:rasid/core/ids/id_generator.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/ledger_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/data/repositories/pending_purchases.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';
import 'package:rasid/features/entries/budget_hint.dart';
import 'package:rasid/features/entries/coverage_dialog.dart';
import 'package:rasid/features/entries/entry_controller.dart';
import 'package:rasid/features/home/presentation/home_controller.dart';
import 'package:rasid/features/plans/plan_screens.dart';
import 'package:rasid/shared/presentation/widgets/amount_keypad.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';
import 'package:rasid/shared/presentation/widgets/app_overlays.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

const _pending = PendingPurchases();
final _unposted = FutureProvider.autoDispose((ref) => _pending.load());

class EntryForm extends ConsumerStatefulWidget {
  const EntryForm({
    this.income = false,
    this.containerId,
    this.entry,
    this.initialAmount,
    this.initialBranch,
    this.onSave,
    super.key,
  });
  final bool income;
  final String? containerId, initialBranch;
  final LedgerEntry? entry;
  final Money? initialAmount;
  final Future<Result<void>> Function(EntryDraft)? onSave;
  @override
  ConsumerState<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends ConsumerState<EntryForm> {
  final title = TextEditingController(), note = TextEditingController();
  late bool income;
  late Money amount;
  late DateTime when;
  String? wallet, category, branch, error, titleError;
  bool saved = false, manualBranch = false;
  int reset = 0;
  final planner = GlobalKey<IncomePlannerState>();
  final amountKey = GlobalKey(), titleKey = GlobalKey();
  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    income = e == null ? widget.income : e.kind == EntryKind.income;
    wallet = e?.containerId ?? widget.containerId;
    category = e?.categoryId;
    branch = e?.branchId ?? widget.initialBranch;
    manualBranch = e != null || branch != null;
    amount = e?.amount.abs() ?? widget.initialAmount ?? Money.zero;
    title.text = e?.title ?? '';
    note.text = e?.note ?? '';
    when = e?.occurredAt.toLocal() ?? ref.read(entryClockProvider).nowLocal();
  }

  @override
  void dispose() {
    title.dispose();
    note.dispose();
    super.dispose();
  }

  String? request;
  bool reviewing = false;
  bool resumed = false;
  Future<void> defer(String? target) async {
    try {
      await _pending.save(
        EntryDraft(
          requestId: request ??= const UuidIdGenerator().next(),
          containerId: wallet!,
          amount: amount,
          title: title.text.trim(),
          note: note.text,
          occurredAt: when,
          branchId: target,
        ),
      );
      if (!mounted) return;
      ref.invalidate(_unposted);
      Navigator.of(context).pop(false);
    } on Object {
      if (mounted) setState(() => error = LedgerStrings.saveError.tr);
    }
  }

  Future<void> discard(String id) async {
    try {
      await _pending.remove(id);
      if (mounted) ref.invalidate(_unposted);
    } on Object {
      if (mounted) setState(() => error = LedgerStrings.saveError.tr);
    }
  }

  void resume(EntryDraft d) => setState(() {
    request = d.requestId;
    wallet = d.containerId;
    when = d.occurredAt.toLocal();
    amount = d.amount;
    title.text = d.title;
    note.text = d.note ?? '';
    branch = d.branchId;
    manualBranch = true;
    resumed = true;
    reset++;
  });
  Future<void> submit(MoneyContainer? selected, bool another) async {
    if (reviewing || saved || ref.read(entrySaveProvider).isLoading) return;
    final planning =
        income &&
            selected?.details.currency == 'EGP' &&
            widget.entry == null &&
            widget.onSave == null
        ? planner.currentState
        : null;
    final linked = planning != null && !planning.walletOnly;
    FocusScope.of(context).unfocus();
    setState(() {
      error = selected == null
          ? LedgerStrings.choose.tr
          : amount.isZero
          ? LedgerStrings.invalid.tr
          : null;
      titleError = !linked && title.text.trim().isEmpty
          ? LedgerStrings.requiredTitle.tr
          : null;
    });
    if (selected == null || error != null || titleError != null) {
      await Scrollable.ensureVisible(
        (error == null ? titleKey : amountKey).currentContext!,
      );
      return;
    }
    if (linked && planning.validation != null) {
      setState(() => planning.issue = planning.validation);
      await Scrollable.ensureVisible(planner.currentContext!);
      return;
    }
    final resolved = income
        ? null
        : resolveBranch(
            branch: branch,
            manual: manualBranch,
            initial: widget.entry?.branchId,
            suggestion: null,
            available:
                ref
                    .read(
                      entryBudgets((
                        day: DateUtils.dateOnly(when),
                        editing: widget.entry?.id,
                      )),
                    )
                    .value
                    ?.keys ??
                const <String>[],
          );
    Allocation? choice;
    if (!income && selected.details.currency == 'EGP') {
      reviewing = true;
      choice = await chooseCoverage(
        context,
        ref,
        amount: amount,
        date: when,
        branch: resolved,
        editing: widget.entry?.id,
        defer: widget.entry == null && widget.onSave == null ? defer : null,
      );
      reviewing = false;
      if (!mounted || choice == null) return;
    }
    final draft = EntryDraft(
      containerId: selected.id,
      amount: amount,
      title: linked && title.text.trim().isEmpty
          ? planning.defaultTitle
          : title.text.trim(),
      note: note.text.trim().isEmpty ? null : note.text.trim(),
      occurredAt: when.toUtc(),
      categoryId: category,
      branchId: choice?.branch ?? resolved,
      coverage: choice?.donors ?? const {},
      installment: choice?.item,
      increase: choice?.increase ?? Money.zero,
      revision: choice?.revision,
      requestId: request ??= const UuidIdGenerator().next(),
    );
    final failure = await ref
        .read(entrySaveProvider.notifier)
        .save(
          draft,
          income: income,
          editId: widget.entry?.id,
          custom: linked ? planning.save : widget.onSave,
        );
    if (!mounted || amountKey.currentContext == null) return;
    if (failure != null) {
      if (linked && planning.issue != null && planner.currentContext != null) {
        await Scrollable.ensureVisible(planner.currentContext!);
        return;
      }
      setState(
        () => error = failure is InsufficientFundsFailure
            ? LedgerStrings.available(
                failure.containerName,
                MoneyFormatter().format(
                  failure.available,
                  currencyCode: selected.details.currency,
                ),
              )
            : failure is ConflictFailure
            ? 'Review your available balances again.'.tr
            : LedgerStrings.saveError.tr,
      );
      await Scrollable.ensureVisible(amountKey.currentContext!);
      return;
    }
    if (!income && widget.entry == null && widget.onSave == null) {
      ref.read(selectedPlanProvider.notifier).choose(null);
    }
    if (resumed) {
      await discard(request!);
      if (!mounted) return;
      resumed = false;
    }
    setState(() => saved = true);
    await Future<void>.delayed(
      Theme.of(context).extension<AppTokens>()!.motion.medium,
    );
    if (!mounted) return;
    if (!another) {
      final router = GoRouter.maybeOf(context);
      if (router != null && widget.entry == null && widget.onSave == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Transaction saved'.tr),
              action: SnackBarAction(
                label: linked ? 'View plan'.tr : 'View wallet'.tr,
                onPressed: () async {
                  if (linked) {
                    router.go('/plan');
                  } else {
                    await router.push<void>('/home/container/${selected.id}');
                  }
                },
              ),
            ),
          );
      }
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      wallet = selected.id;
      request = null;
      title.clear();
      note.clear();
      category = null;
      branch = null;
      manualBranch = false;
      amount = Money.zero;
      reset++;
      saved = false;
      when = ref.read(entryClockProvider).nowLocal();
    });
    await Scrollable.ensureVisible(amountKey.currentContext!);
  }

  @override
  Widget build(BuildContext context) {
    final wallets = ref.watch(homeContainersProvider);
    final busy = ref.watch(entrySaveProvider).isLoading || saved;
    return Scaffold(
      body: wallets.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: ErrorState(
            message: AppStrings.homeLoadError.tr,
            retryLabel: AppStrings.retry.tr,
            onRetry: () => ref.invalidate(homeContainersProvider),
          ),
        ),
        data: (items) {
          wallet ??= items.firstOrNull?.id;
          final selected = items.where((w) => w.id == wallet).firstOrNull;
          return AppSheet(
            title: widget.entry != null
                ? LedgerStrings.edit.tr
                : income
                ? AppStrings.income.tr
                : AppStrings.purchase.tr,
            closeLabel: AppStrings.close.tr,
            body: items.isEmpty
                ? EmptyState(
                    title: AppStrings.yourContainers.tr,
                    message: LedgerStrings.noWallet.tr,
                    actionLabel: AppStrings.createFirstContainer.tr,
                    onAction: () => context.push('/home/containers/new'),
                  )
                : AbsorbPointer(
                    absorbing: busy,
                    child: fields(items, selected),
                  ),
            footer: items.isEmpty
                ? null
                : SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: AppStrings.save.tr,
                            isLoading: busy && !saved,
                            isSuccess: saved,
                            onPressed: busy
                                ? null
                                : () => submit(selected, false),
                          ),
                        ),
                        if (widget.entry == null && widget.onSave == null)
                          Expanded(
                            child: AppButton(
                              label: LedgerStrings.another.tr,
                              variant: AppButtonVariant.tonal,
                              onPressed: busy
                                  ? null
                                  : () => submit(selected, true),
                            ),
                          ),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget fields(List<MoneyContainer> items, MoneyContainer? selected) {
    final t = Theme.of(context).extension<AppTokens>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: t.space.sm,
      children: [
        if (!income && widget.entry == null && widget.onSave == null)
          for (final d in ref.watch(_unposted).value ?? <EntryDraft>[])
            ListTile(
              title: Text('Unposted purchase'.tr),
              subtitle: Text(d.title),
              onTap: () => resume(d),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: Text('Delete draft?'.tr),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c, false),
                          child: Text('Cancel'.tr),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(c, true),
                          child: Text('Confirm'.tr),
                        ),
                      ],
                    ),
                  );
                  if (ok == true && mounted) await discard(d.requestId!);
                },
              ),
            ),
        KeyedSubtree(
          key: amountKey,
          child:
              widget.entry?.reconciliationId != null ||
                  widget.initialAmount != null && widget.onSave != null
              ? Column(
                  children: [
                    MoneyText(
                      money: amount,
                      currencyCode: selected?.details.currency ?? 'EGP',
                    ),
                    Text(selected?.details.name ?? ''),
                    if (error != null) Text(error!),
                  ],
                )
              : AmountKeypad(
                  key: ValueKey(reset),
                  initial: amount,
                  error: error,
                  currencyCode: selected?.details.currency ?? '',
                  onChanged: (v) => setState(() {
                    amount = v;
                    error = null;
                  }),
                ),
        ),
        if (widget.entry == null && widget.onSave == null)
          SegmentedToggle<bool>(
            options: {
              false: AppStrings.purchase.tr,
              true: AppStrings.income.tr,
            },
            value: income,
            onChanged: (v) => setState(() {
              if (v) {
                request = null;
                resumed = false;
              }
              income = v;
              category = null;
              branch = null;
              manualBranch = false;
              error = null;
            }),
          ),
        if (widget.entry?.reconciliationId == null &&
            !(widget.initialAmount != null && widget.onSave != null))
          choice(
            LedgerStrings.container.tr,
            {for (final w in items) w.id: w.details.name},
            selected?.id,
            (id) => setState(() {
              wallet = id;
              error = null;
            }),
            optional: false,
          ),
        TextField(
          key: titleKey,
          controller: title,
          maxLength: 100,
          decoration: InputDecoration(
            labelText: LedgerStrings.title.tr,
            errorText: titleError,
          ),
        ),
        if (income &&
            selected?.details.currency == 'EGP' &&
            widget.entry == null &&
            widget.onSave == null)
          IncomePlanner(key: planner, date: when, amount: amount),
        ...options(),
        if (widget.entry?.reconciliationId == null)
          Wrap(
            children: [
              TextButton.icon(
                icon: const Icon(Icons.today_outlined),
                onPressed: date,
                label: Text(
                  MaterialLocalizations.of(context).formatMediumDate(when),
                ),
              ),
              TextButton.icon(
                icon: const Icon(Icons.schedule),
                onPressed: time,
                label: Text(TimeOfDay.fromDateTime(when).format(context)),
              ),
            ],
          ),
        TextField(
          controller: note,
          maxLength: 500,
          maxLines: 2,
          decoration: InputDecoration(labelText: LedgerStrings.note.tr),
        ),
      ],
    );
  }

  List<Widget> options() {
    final budgets =
        ref
            .watch(
              entryBudgets((
                day: DateUtils.dateOnly(when),
                editing: widget.entry?.id,
              )),
            )
            .value ??
        {};
    final branches = {
      for (final e in budgets.entries) e.key: e.value.name.branchLabel,
    };

    final selected = resolveBranch(
      branch: branch,
      manual: manualBranch,
      initial: widget.entry?.branchId,
      suggestion: null,
      available: branches.keys,
    );
    final hint = budgets[selected];
    return [
      if (!income)
        choice(
          LedgerStrings.branch.tr,
          branches,
          selected,
          (id) => setState(() {
            manualBranch = true;
            branch = id;
          }),
          symbols: {
            for (final e in budgets.entries)
              e.key: DuoIcon(
                e.value.icon,
                color: IconPalette.resolve(
                  e.value.color,
                  Theme.of(context).colorScheme.primary,
                ),
              ),
          },
        ),
      if (!income && hint != null) BudgetHint(budget: hint, amount: amount),
    ];
  }

  Widget choice(
    String label,
    Map<String, String> options,
    String? value,
    ValueChanged<String?> changed, {
    bool optional = true,
    Map<String, Widget> symbols = const {},
  }) => DropdownButtonFormField<String>(
    key: ValueKey((label, value, options.containsKey(value))),
    initialValue: options.containsKey(value) ? value : null,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      if (optional)
        DropdownMenuItem(value: '', child: Text(LedgerStrings.none.tr)),
      for (final e in options.entries)
        DropdownMenuItem(
          value: e.key,
          child: symbols.containsKey(e.key)
              ? Row(
                  children: [
                    symbols[e.key]!,
                    Expanded(
                      child: Text(e.value, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                )
              : Text(e.value),
        ),
    ],
    onChanged: (v) => changed(v == '' ? null : v),
  );
  Future<void> date() async {
    final d = await showDatePicker(
      context: context,
      initialDate: when,
      firstDate: DateTime(1),
      lastDate: DateTime(9999),
    );
    if (mounted && d != null) {
      setState(
        () => when = DateTime(d.year, d.month, d.day, when.hour, when.minute),
      );
    }
  }

  Future<void> time() async {
    final d = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(when),
    );
    if (mounted && d != null) {
      setState(
        () =>
            when = DateTime(when.year, when.month, when.day, d.hour, d.minute),
      );
    }
  }
}
