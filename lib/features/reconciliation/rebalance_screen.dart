// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/strings/rebalance_strings.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/entries/entry_controller.dart';
import 'package:rasid/features/entries/entry_form.dart';
import 'package:rasid/features/entries/ledger_changes.dart';
import 'package:rasid/features/plans/plan_screens.dart';
import 'package:rasid/features/reconciliation/rebalance_controller.dart';
import 'package:rasid/shared/presentation/widgets/amount_keypad.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

class RebalanceScreen extends ConsumerStatefulWidget {
  const RebalanceScreen({required this.containerId, super.key});
  final String containerId;
  @override
  ConsumerState<RebalanceScreen> createState() => _RebalanceState();
}

class _RebalanceState extends ConsumerState<RebalanceScreen> {
  Money? magnitude;
  bool negative = false;
  bool expense = false;
  String? incomePlan;
  ReconciliationReason? reason;
  String? error;
  final note = TextEditingController();
  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  Future<void> record(Money actual, Money difference, Money expected) async {
    final choice = difference.isZero
        ? ReconciliationReason.checkedOk
        : reason ?? ReconciliationReason.unknown;
    final controller = ref.read(rebalanceProvider.notifier);
    if (expense && difference.isNegative) {
      final saved = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => EntryForm(
            containerId: widget.containerId,
            initialAmount: difference.abs(),
            onSave: (purchase) => controller.save(
              widget.containerId,
              actual,
              choice,
              expectedBalance: expected,
              purchase: purchase,
              note: note.text.isEmpty ? null : note.text,
            ),
          ),
        ),
      );
      if (!mounted || saved != true) return;
    } else {
      final result = await controller.save(
        widget.containerId,
        actual,
        choice,
        expectedBalance: expected,
        incomePlan: difference.value > 0 ? incomePlan : null,
        note: note.text.trim(),
      );
      if (!mounted) return;
      if (result is FailureResult<void>) {
        setState(() => error = RebalanceStrings.failed.tr);
        return;
      }
    }
    if (incomePlan == null &&
        difference.value > 0 &&
        ref
                .read(checkWalletProvider(widget.containerId))
                .value
                ?.details
                .currency ==
            'EGP') {
      final navigator = Navigator.of(context, rootNavigator: true);
      final id = widget.containerId;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Plan this increase?'.tr),
          action: SnackBarAction(
            label: 'View plan'.tr,
            onPressed: () async {
              if (navigator.mounted) await planIncrease(navigator.context, id);
            },
          ),
        ),
      );
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallet = ref.watch(checkWalletProvider(widget.containerId));
    final busy = ref.watch(rebalanceProvider).isLoading;
    return Scaffold(
      appBar: AppBar(
        title: Text(RebalanceStrings.title.tr),
        actions: [
          AppIconButton(
            label: RebalanceStrings.history.tr,
            icon: Icons.history,
            onPressed: () => context.push(
              '/home/container/${widget.containerId}/reconciliations',
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: wallet.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              Center(child: Text(AppStrings.containerLoadError.tr)),
          data: (row) => row == null
              ? Text(AppStrings.containerNotFound.tr)
              : _form(row, busy),
        ),
      ),
    );
  }

  Widget _form(MoneyContainer wallet, bool busy) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final actual = negative
        ? -(magnitude ?? Money.zero)
        : (magnitude ?? Money.zero);
    final delta = checkDifference(actual, wallet.balance);
    final code = wallet.details.currency;
    return AbsorbPointer(
      absorbing: busy,
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.all(t.space.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(wallet.details.name, style: t.text.headingM),
            Text(RebalanceStrings.expected.tr),
            MoneyText(
              money: wallet.balance,
              currencyCode: code,
              style: t.text.displayL,
            ),
            SizedBox(height: t.space.md),
            Text(RebalanceStrings.actual.tr),
            AmountKeypad(
              currencyCode: code,
              onChanged: (value) => setState(() {
                magnitude = value;
                reason = null;
                expense = false;
                incomePlan = null;
                error = null;
              }),
            ),
            if (wallet.details.allowNegative)
              SwitchListTile(
                title: Text(RebalanceStrings.negative.tr),
                value: negative,
                onChanged: (value) => setState(() {
                  negative = value;
                  reason = null;
                  expense = false;
                  incomePlan = null;
                  error = null;
                }),
              ),
            if (magnitude != null && delta != null) ...[
              Text(RebalanceStrings.difference.tr),
              AnimatedMoneyText(
                money: delta,
                currencyCode: code,
                showSign: true,
                colorBySign: true,
                style: t.text.headingL,
              ),
              if (!delta.isZero) ...[
                if (code == 'EGP' &&
                    delta.isNegative &&
                    delta.value != -9223372036854775808)
                  SwitchListTile(
                    title: Text('Count as a purchase'.tr),
                    subtitle: Text(
                      (expense
                              ? 'Choose the branch on the next screen.'
                              : 'Balance only. No plan expense.')
                          .tr,
                    ),
                    value: expense,
                    onChanged: (v) => setState(() {
                      expense = v;
                      if (!v &&
                          reason == ReconciliationReason.forgottenExpense) {
                        reason = null;
                      }
                    }),
                  ),
                if (code == 'EGP' && delta.value > 0)
                  IncomePeriodPicker(
                    date: ref.read(entryClockProvider).nowLocal(),
                    value: incomePlan,
                    onChanged: (v) => setState(() => incomePlan = v),
                  ),
                ExpansionTile(
                  title: Text('Reason (optional)'.tr),
                  subtitle: Text(
                    RebalanceStrings
                        .reasons[reason ?? ReconciliationReason.unknown]!
                        .tr,
                  ),
                  children: [
                    for (final option in ReconciliationReason.values)
                      if (option != ReconciliationReason.checkedOk &&
                          (option != ReconciliationReason.forgottenExpense ||
                              expense))
                        ListTile(
                          title: Text(RebalanceStrings.reasons[option]!.tr),
                          selected: reason == option,
                          onTap: () => setState(() => reason = option),
                        ),
                  ],
                ),
              ],
            ],
            AppTextField(label: RebalanceStrings.note.tr, controller: note),
            if (error != null || delta == null)
              Text(
                error ?? RebalanceStrings.failed.tr,
                style: t.text.bodyM.copyWith(color: t.color.error),
              ),
            SizedBox(height: t.space.md),
            AppButton(
              label: RebalanceStrings.confirm.tr,
              isLoading: busy,
              onPressed: magnitude == null || delta == null
                  ? null
                  : () => record(actual, delta, wallet.balance),
            ),
            SizedBox(height: t.space.xxl),
          ],
        ),
      ),
    );
  }
}

class ReconciliationHistoryScreen extends ConsumerWidget {
  const ReconciliationHistoryScreen({required this.containerId, super.key});
  final String containerId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(checkWalletProvider(containerId));
    final checks = ref.watch(checkHistoryProvider(containerId));
    final code = wallet.value?.details.currency;
    return Scaffold(
      appBar: AppBar(title: Text(RebalanceStrings.history.tr)),
      body: checks.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(AppStrings.containerLoadError.tr)),
        data: (rows) {
          if (rows.isEmpty) {
            return Center(child: Text(RebalanceStrings.empty.tr));
          }
          if (code == null) {
            return wallet.isLoading
                ? const Center(child: CircularProgressIndicator())
                : Center(child: Text(AppStrings.containerLoadError.tr));
          }
          return ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              return ListTile(
                title: Text(RebalanceStrings.reasons[row.reason]!.tr),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat.yMMMd().add_jm().format(row.date.toLocal()),
                    ),
                    Text(RebalanceStrings.expected.tr),
                    MoneyText(money: row.expected, currencyCode: code),
                    Text(RebalanceStrings.actual.tr),
                    MoneyText(money: row.actual, currencyCode: code),
                    Text(RebalanceStrings.difference.tr),
                    MoneyText(
                      money: row.difference,
                      showSign: true,
                      currencyCode: code,
                    ),
                    if (row.note?.isNotEmpty == true) Text(row.note!),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
