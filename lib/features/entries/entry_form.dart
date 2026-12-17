// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/application/providers/entry_budget_provider.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/formatting/money_formatter.dart';
import 'package:rasid/core/icons/icon_palette.dart';
import 'package:rasid/core/icons/icon_registry.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/ledger_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';
import 'package:rasid/features/entries/budget_hint.dart';
import 'package:rasid/features/entries/entry_controller.dart';
import 'package:rasid/features/home/presentation/home_controller.dart';
import 'package:rasid/shared/presentation/widgets/amount_keypad.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';
import 'package:rasid/shared/presentation/widgets/app_overlays.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';

class EntryForm extends ConsumerStatefulWidget {
  const EntryForm({
    this.income = false,
    this.containerId,
    this.entry,
    this.initialAmount,
    this.onSave,
    super.key,
  });
  final bool income;
  final String? containerId;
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
  final amountKey = GlobalKey(), titleKey = GlobalKey();
  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    income = e == null ? widget.income : e.kind == EntryKind.income;
    wallet = e?.containerId ?? widget.containerId;
    category = e?.categoryId;
    branch = e?.branchId;
    manualBranch = e != null;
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

  Future<void> submit(MoneyContainer? selected, bool another) async {
    if (saved || ref.read(entrySaveProvider).isLoading) return;
    FocusScope.of(context).unfocus();
    setState(() {
      error = selected == null
          ? LedgerStrings.choose.tr
          : amount.isZero
          ? LedgerStrings.invalid.tr
          : null;
      titleError = title.text.trim().isEmpty
          ? LedgerStrings.requiredTitle.tr
          : null;
    });
    if (selected == null || error != null || titleError != null) {
      await Scrollable.ensureVisible(
        (error == null ? titleKey : amountKey).currentContext!,
      );
      return;
    }
    final draft = EntryDraft(
      containerId: selected.id,
      amount: amount,
      title: title.text.trim(),
      note: note.text.trim().isEmpty ? null : note.text.trim(),
      occurredAt: when.toUtc(),
      categoryId: category,
      branchId: income
          ? null
          : resolveBranch(
              branch: branch,
              manual: manualBranch,
              initial: widget.entry?.branchId,
              suggestion: ref.read(categoriesProvider).value?[category]?.branch,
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
            ),
    );
    final failure = await ref
        .read(entrySaveProvider.notifier)
        .save(
          draft,
          income: income,
          editId: widget.entry?.id,
          custom: widget.onSave,
        );
    if (!mounted || amountKey.currentContext == null) return;
    if (failure != null) {
      setState(
        () => error = failure is InsufficientFundsFailure
            ? LedgerStrings.available(
                failure.containerName,
                MoneyFormatter().format(
                  failure.available,
                  currencyCode: selected.details.currency,
                ),
              )
            : LedgerStrings.saveError.tr,
      );
      await Scrollable.ensureVisible(amountKey.currentContext!);
      return;
    }
    setState(() => saved = true);
    await Future<void>.delayed(
      Theme.of(context).extension<AppTokens>()!.motion.medium,
    );
    if (!mounted) return;
    if (!another) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      wallet = selected.id;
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
        KeyedSubtree(
          key: amountKey,
          child: AmountKeypad(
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
              income = v;
              category = null;
              branch = null;
              manualBranch = false;
              error = null;
            }),
          ),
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
        ...options(),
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
    final categories = ref.watch(categoriesProvider).value ?? {};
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
    final suggested = categories[category]?.branch;
    final selected = resolveBranch(
      branch: branch,
      manual: manualBranch,
      initial: widget.entry?.branchId,
      suggestion: suggested,
      available: branches.keys,
    );
    final hint = budgets[selected];
    return [
      choice(
        LedgerStrings.category.tr,
        {
          for (final e in categories.entries)
            if (e.value.direction == 'both' ||
                e.value.direction == (income ? 'in' : 'out'))
              e.key: e.value.name.tr,
        },
        category,
        (id) => setState(() {
          category = id;
          if (branch != null && !branches.containsKey(branch)) {
            manualBranch = false;
            branch = null;
          }
        }),
      ),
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
      if (!income && manualBranch && (category != null || branch != null)) ...[
        Text(LedgerStrings.onlyThisPurchase.tr),
        if (branches.containsKey(suggested) && branch != suggested)
          TextButton(
            onPressed: () => setState(() {
              manualBranch = false;
              branch = null;
            }),
            child: Text(
              '${LedgerStrings.useSuggestion.tr} · ${branches[suggested]}',
            ),
          ),
      ] else if (!income && suggested != null)
        Text(
          selected == null
              ? LedgerStrings.unavailable.tr
              : '${LedgerStrings.suggested.tr} · ${categories[category]?.name.tr}',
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
