// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/rebalance_strings.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/entries/entry_form.dart';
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
  ReconciliationReason? reason;
  String? error;
  final note = TextEditingController();
  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  Future<void> record(Money actual, Money difference) async {
    final choice = difference.isZero ? ReconciliationReason.checkedOk : reason;
    if (choice == null) {
      setState(() => error = RebalanceStrings.missing);
      return;
    }
    final controller = ref.read(rebalanceProvider.notifier);
    if (choice == ReconciliationReason.forgottenExpense) {
      final saved = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => EntryForm(
            containerId: widget.containerId,
            initialAmount: difference.abs(),
            onSave: (purchase) => controller.save(
              widget.containerId,
              actual,
              choice,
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
        note: note.text.trim(),
      );
      if (!mounted) return;
      if (result is FailureResult<void>) {
        setState(() => error = RebalanceStrings.failed);
        return;
      }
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
        title: const Text(RebalanceStrings.title),
        actions: [
          AppIconButton(
            label: RebalanceStrings.history,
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
              const Center(child: Text(AppStrings.containerLoadError)),
          data: (row) => row == null
              ? const Text(AppStrings.containerNotFound)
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
            const Text(RebalanceStrings.expected),
            MoneyText(
              money: wallet.balance,
              currencyCode: code,
              style: t.text.displayL,
            ),
            SizedBox(height: t.space.md),
            const Text(RebalanceStrings.actual),
            AmountKeypad(
              currencyCode: code,
              onChanged: (value) => setState(() {
                magnitude = value;
                reason = null;
              }),
            ),
            if (wallet.details.allowNegative)
              SwitchListTile(
                title: const Text(RebalanceStrings.negative),
                value: negative,
                onChanged: (value) => setState(() {
                  negative = value;
                  reason = null;
                }),
              ),
            if (magnitude != null && delta != null) ...[
              const Text(RebalanceStrings.difference),
              AnimatedMoneyText(
                money: delta,
                currencyCode: code,
                showSign: true,
                colorBySign: true,
                style: t.text.headingL,
              ),
              if (!delta.isZero)
                for (final option in ReconciliationReason.values)
                  if (option != ReconciliationReason.checkedOk &&
                      (option != ReconciliationReason.forgottenExpense ||
                          (delta.isNegative &&
                              delta.value != -9223372036854775808)))
                    ListTile(
                      title: Text(RebalanceStrings.reasons[option]!),
                      selected: reason == option,
                      trailing: reason == option
                          ? const Icon(Icons.check)
                          : null,
                      onTap: () => setState(() {
                        reason = option;
                        error = null;
                      }),
                    ),
            ],
            AppTextField(label: RebalanceStrings.note, controller: note),
            if (error != null || delta == null)
              Text(
                error ?? RebalanceStrings.failed,
                style: t.text.bodyM.copyWith(color: t.color.error),
              ),
            SizedBox(height: t.space.md),
            AppButton(
              label: RebalanceStrings.confirm,
              isLoading: busy,
              onPressed: magnitude == null || delta == null
                  ? null
                  : () => record(actual, delta),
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
      appBar: AppBar(title: const Text(RebalanceStrings.history)),
      body: checks.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text(AppStrings.containerLoadError)),
        data: (rows) {
          if (rows.isEmpty) {
            return const Center(child: Text(RebalanceStrings.empty));
          }
          if (code == null) {
            return wallet.isLoading
                ? const Center(child: CircularProgressIndicator())
                : const Center(child: Text(AppStrings.containerLoadError));
          }
          return ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              return ListTile(
                title: Text(RebalanceStrings.reasons[row.reason]!),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat.yMMMd().add_jm().format(row.date.toLocal()),
                    ),
                    const Text(RebalanceStrings.expected),
                    MoneyText(money: row.expected, currencyCode: code),
                    const Text(RebalanceStrings.actual),
                    MoneyText(money: row.actual, currencyCode: code),
                    const Text(RebalanceStrings.difference),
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
