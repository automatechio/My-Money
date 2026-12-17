// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/strings/rebalance_strings.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/reconciliation_repository.dart';
import 'package:rasid/features/reconciliation/rebalance_controller.dart';

class RebalanceDueBadge extends ConsumerWidget {
  const RebalanceDueBadge({required this.container, super.key});
  final MoneyContainer container;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(reminderDaysProvider).value;
    if (days == null ||
        !rebalanceDue(
          container.lastReconciledAt,
          days,
          const SystemAppClock(),
        )) {
      return const SizedBox.shrink();
    }
    final t = Theme.of(context).extension<AppTokens>()!;
    return Text(
      RebalanceStrings.due.tr,
      style: t.text.caption.copyWith(color: t.color.warning),
    );
  }
}
