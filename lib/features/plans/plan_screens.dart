// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/formatting/money_formatter.dart';
import 'package:rasid/core/icons/icon_palette.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/privacy_scope.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/data/database/app_database.dart'
    show EntryRecord, BranchRecord, MonthlyPlanRecord, PlanBranchLimitRecord;
import 'package:rasid/data/repositories/branch_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/data/repositories/template_library.dart';
import 'package:rasid/domain/engine/branch_progress.dart';
import 'package:rasid/domain/engine/distribution_engine.dart';
import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/features/home/presentation/home_controller.dart';
import 'package:rasid/features/plans/branch_editor_logic.dart';
import 'package:rasid/features/plans/plan_commands.dart';
import 'package:rasid/features/plans/plan_strings.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';
import 'package:rasid/shared/presentation/widgets/budget_charts.dart';
import 'package:rasid/shared/presentation/widgets/icon_color_picker.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

part 'branch_editor.dart';
part 'plan_setup.dart';
part 'plan_builder.dart';
part 'plan_presets.dart';
part 'payday.dart';
part 'plan_settings.dart';
part 'plan_tab.dart';

typedef S = PlanStrings;
const _modes = {
  LimitMode.percent: S.percent,
  LimitMode.fixed: S.fixed,
  LimitMode.remainder: S.remainder,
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
final _categories = StreamProvider(
  (ref) => ref.watch(_branchesRepo).categories(),
);
final _mapping = StreamProvider((ref) => ref.watch(_branchesRepo).mappings());
final _today = Provider.autoDispose(
  (ref) => ref.watch(appDatabaseProvider).clock.nowLocal(),
);

String _failure(AppFailure failure) => switch (failure) {
  ConflictFailure() => S.duplicate,
  ValidationFailure() => S.invalid,
  PlanOverAllocatedFailure(:final overage) =>
    '${S.over} ${MoneyFormatter().format(overage)}',
  MultipleRemainderBranchesFailure() => S.tooMany,
  ArchivedContainerFailure() => S.different,
  InsufficientFundsFailure() => S.insufficient,
  _ => S.failed,
};
bool _ok<T>(BuildContext context, Result<T> result) {
  if (!context.mounted) return false;
  if (result is FailureResult<T>) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(_failure(result.failure))));
    return false;
  }
  return true;
}

Widget _waiting(bool error) => Scaffold(
  appBar: AppBar(title: const Text(S.plan)),
  body: Center(
    child: error
        ? const Text(S.loadingError)
        : const CircularProgressIndicator(),
  ),
);
Widget _page(String title, List<Widget> children) => Scaffold(
  appBar: AppBar(title: Text(title)),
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
            SizedBox(height: s.xxl),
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
  ValueChanged<T> change,
) => DropdownButtonFormField<T>(
  key: ValueKey((label, value)),
  initialValue: value,
  isExpanded: true,
  decoration: InputDecoration(labelText: label),
  items: [
    for (final e in options.entries)
      DropdownMenuItem(
        value: e.key,
        child: Text(e.value, overflow: TextOverflow.ellipsis),
      ),
  ],
  onChanged: (v) {
    if (v != null) change(v);
  },
);
Widget _line(String label, Money amount) => Row(
  children: [
    Expanded(child: Text(label)),
    Flexible(child: MoneyText(money: amount)),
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
            child: const Text(S.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text(S.confirm),
          ),
        ],
      ),
    ) ??
    false;
MonthlyPlanRecord? _chosen(List<MonthlyPlanRecord> plans, String? id) =>
    id == null
    ? plans.where((p) => p.status == 'active').firstOrNull ?? plans.firstOrNull
    : plans.where((p) => p.id == id).firstOrNull;
