// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/formatting/money_formatter.dart';
import 'package:rasid/core/icons/icon_palette.dart';
import 'package:rasid/core/icons/icon_registry.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/privacy_scope.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/data/database/app_database.dart'
    show EntryRecord, BranchRecord, MonthlyPlanRecord, PlanBranchLimitRecord;
import 'package:rasid/data/repositories/branch_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/data/repositories/template_library.dart';
import 'package:rasid/domain/engine/branch_progress.dart';
import 'package:rasid/domain/engine/carry.dart';
import 'package:rasid/domain/engine/distribution_engine.dart';
import 'package:rasid/domain/engine/installment.dart';
import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart'
    show MoneyContainer;
import 'package:rasid/domain/repositories/entry_repository.dart'
    show EntryDraft;
import 'package:rasid/features/home/presentation/home_controller.dart';
import 'package:rasid/features/plans/branch_editor_logic.dart';
import 'package:rasid/features/plans/plan_commands.dart';
import 'package:rasid/features/plans/plan_strings.dart';
import 'package:rasid/features/shell/presentation/app_shell.dart'
    show showQuickActions;
import 'package:rasid/shared/presentation/widgets/app_controls.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';
import 'package:rasid/shared/presentation/widgets/budget_charts.dart';
import 'package:rasid/shared/presentation/widgets/icon_color_picker.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

part 'branch_editor.dart';
part 'income_planner.dart';
part 'installments.dart';
part 'payday.dart';
part 'plan_builder.dart';
part 'plan_presets.dart';
part 'plan_settings.dart';
part 'plan_setup.dart';
part 'plan_tab.dart';
part 'plan_overview.dart';
part 'branch_summary.dart';

Widget _symbol(BuildContext context, String icon, String color) => DuoIcon(
  icon,
  color: IconPalette.resolve(
    color,
    Theme.of(context).extension<AppTokens>()!.color.accent,
  ),
);
typedef S = PlanStrings;
Map<LimitMode, String> get _modes => {
  LimitMode.percent: S.percent.tr,
  LimitMode.fixed: S.fixed.tr,
  LimitMode.remainder: S.remainder.tr,
};
final _repo = Provider((ref) => PlanRepository(ref.watch(appDatabaseProvider)));
final _branchesRepo = Provider(
  (ref) => BranchRepository(ref.watch(appDatabaseProvider)),
);
final _plans = StreamProvider((ref) => ref.watch(_repo).watchPlans());
final _branches = StreamProvider((ref) => ref.watch(_branchesRepo).watch());
final _archived = StreamProvider(
  (ref) => ref.watch(_branchesRepo).watch(archived: true),
);
final _limits = StreamProvider.autoDispose.family(
  (ref, String id) => ref.watch(_repo).limits(id),
);
final _incomes = StreamProvider.autoDispose.family(
  (ref, String id) => ref.watch(_repo).incomes(id),
);
final _settings = StreamProvider((ref) => ref.watch(_repo).settings());
final _today = Provider.autoDispose(
  (ref) => ref.watch(appDatabaseProvider).clock.nowLocal(),
);

Widget _shortfall(Money gap) => Builder(
  builder: (context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    return Column(
      spacing: t.space.sm,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _metric(context, 'Targets above current income'.tr, gap),
        Text(
          'Fixed targets stay in place. Percentages and the remainder will update when income covers the plan.'
              .tr,
          style: t.text.label,
        ),
      ],
    );
  },
);

String _incomeFailure(
  BuildContext context,
  AppFailure failure, {
  bool preview = false,
}) {
  if (failure is! PlanOverAllocatedFailure) return _failure(failure);
  final gap = MoneyFormatter().format(
    failure.overage,
    obscured: PrivacyScope.hidden(context),
  );
  final prefix = preview ? '' : '${'Income not saved.'.tr} ';
  return '$prefix${'Branch targets exceed the available income by'.tr} $gap. ${'Reduce targets or use + → Income → Wallet only.'.tr}';
}

String _failure(AppFailure failure) => switch (failure) {
  ConflictFailure() => S.duplicate.tr,
  ValidationFailure() => S.invalid.tr,
  PlanOverAllocatedFailure(:final overage) =>
    '${S.over.tr} ${MoneyFormatter().format(overage)}',
  MultipleRemainderBranchesFailure() => S.tooMany.tr,
  ArchivedContainerFailure() => S.different.tr,
  EarlyFundingFailure() => S.earlyShort.tr,
  InsufficientFundsFailure() => S.insufficient.tr,
  _ => S.failed.tr,
};
bool _ok<T>(BuildContext context, Result<T> result, {bool income = false}) {
  if (!context.mounted) return false;
  if (result is FailureResult<T>) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          income
              ? _incomeFailure(context, result.failure)
              : _failure(result.failure),
        ),
      ),
    );
    return false;
  }
  return true;
}

Widget _waiting(bool error) => Scaffold(
  appBar: AppBar(title: Text(S.plan.tr)),
  body: Center(
    child: error ? Text(S.loadingError.tr) : const CircularProgressIndicator(),
  ),
);
Widget _quickAdd(BuildContext context) => Padding(
  padding: EdgeInsetsDirectional.only(
    end: Theme.of(context).extension<AppTokens>()!.space.sm,
  ),
  child: IconButton.filled(
    style: IconButton.styleFrom(
      foregroundColor: Theme.of(context)
          .extension<AppTokens>()!
          .color
          .textOnAccent,
      backgroundColor: Theme.of(context).extension<AppTokens>()!.color.accent,
    ),
    tooltip: AppStrings.quickAdd.tr,
    onPressed: () => showQuickActions(context),
    icon: const Icon(Icons.add),
  ),
);

Widget _page(String title, List<Widget> children, {Widget? quickAdd}) =>
    Scaffold(
      appBar: AppBar(
        title: quickAdd == null
            ? Text(title)
            : FittedBox(fit: BoxFit.scaleDown, child: Text(title)),
        actions: quickAdd != null ? [quickAdd] : null,
      ),
      body: SafeArea(
        child: Builder(
          builder: (context) {
            final s = Theme.of(context).extension<AppTokens>()!.space;
            return ListView(
              padding: EdgeInsetsDirectional.all(s.screen),
              children: [
                for (final child in children)
                  Padding(
                    padding: EdgeInsetsDirectional.only(bottom: s.md),
                    child: child,
                  ),
                SizedBox(height: s.xxl + kFloatingActionButtonMargin + 56),
              ],
            );
          },
        ),
      ),
    );
Widget _number(
  String label,
  TextEditingController controller, [
  VoidCallback? changed,
]) => TextField(
  controller: controller,
  decoration: InputDecoration(labelText: label),
  keyboardType: const TextInputType.numberWithOptions(decimal: true),
  onChanged: (_) => changed?.call(),
);
Widget _select<T>(
  String label,
  T value,
  Map<T, String> options,
  ValueChanged<T> change, {
  Map<T, BranchRecord>? symbols,
}) => DropdownButtonFormField<T>(
  key: ValueKey((label, value)),
  initialValue: value,
  isExpanded: true,
  decoration: InputDecoration(labelText: label),
  items: [
    for (final e in options.entries)
      DropdownMenuItem(
        value: e.key,
        child: Row(
          children: [
            if (symbols?[e.key] case final b?)
              Builder(builder: (context) => _symbol(context, b.icon, b.color)),
            Expanded(child: Text(e.value, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
  ],
  onChanged: (v) {
    if (v != null) change(v);
  },
);
Widget _line(String label, Money amount) => Wrap(
  alignment: WrapAlignment.spaceBetween,
  crossAxisAlignment: WrapCrossAlignment.center,
  spacing: 12,
  runSpacing: 4,
  children: [
    Text(label),
    FittedBox(
      fit: BoxFit.scaleDown,
      child: MoneyText(money: amount),
    ),
  ],
);
Future<bool> _confirm(BuildContext context, String message) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(S.cancel.tr),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(S.confirm.tr),
          ),
        ],
      ),
    ) ??
    false;
MonthlyPlanRecord? _chosen(List<MonthlyPlanRecord> plans, String? id) =>
    id == null
    ? plans.where((p) => p.status == 'active').firstOrNull ?? plans.firstOrNull
    : plans.where((p) => p.id == id).firstOrNull;
