import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart' show EntryRecord;
import 'package:rasid/data/repositories/branch_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';

final planCommandsProvider = Provider((ref) {
  final db = ref.watch(appDatabaseProvider);
  return PlanCommands(PlanRepository(db), BranchRepository(db));
});

/// One pending command at a time prevents two taps from posting two incomes.
class PlanCommands {
  PlanCommands(this._plans, this._branches);
  final PlanRepository _plans;
  final BranchRepository _branches;
  bool _pending = false;
  Future<Result<T>> _run<T>(Future<Result<T>> Function() action) async {
    if (_pending) return const FailureResult(ConflictFailure());
    _pending = true;
    try {
      return await action();
    } finally {
      _pending = false;
    }
  }

  Future<Result<String>> create(DateTime date, {List<TemplateRule>? rules}) =>
      _run(() => _plans.create(date, rules: rules));
  Future<Result<void>> addRule(String id, TemplateRule rule) =>
      _run(() => _plans.addRule(id, rule));
  Future<Result<void>> replaceDraft(String id, List<TemplateRule> rules) =>
      _run(() => _plans.replaceDraft(id, rules));
  Future<Result<void>> removeBranch(String id, String branch) =>
      _run(() => _plans.removeBranch(id, branch));
  Future<Result<String>> linkExisting(
    String id,
    EntryRecord source, {
    String? target,
  }) => _run(() => _plans.linkExisting(id, source, target: target));
  Future<Result<void>> detachIncome(String link) =>
      _run(() => _plans.detachIncome(link));
  Future<Result<void>> activate(String id) => _run(() => _plans.activate(id));
  Future<Result<void>> removeIncome(String link) =>
      _run(() => _plans.removeIncome(link));
  Future<Result<void>> settingsUpdate(int day, int reminder) =>
      _run(() => _plans.settingsUpdate(day, reminder));
  Future<Result<void>> addBranch(String id, String branch) =>
      _run(() => _plans.addBranch(id, branch));
  Future<Result<void>> editLimit(
    String id,
    String branch,
    LimitMode mode,
    int? value,
  ) => _run(() => _plans.editLimit(id, branch, mode, value));
  Future<Result<String>> addIncome(
    String id, {
    required String containerId,
    required Money amount,
    required String label,
    required DateTime date,
    String? target,
  }) => _run(
    () => _plans.addIncome(
      id,
      containerId: containerId,
      amount: amount,
      label: label,
      date: date,
      target: target,
    ),
  );
  Future<Result<String>> save({
    String? id,
    required String name,
    required String icon,
    required String color,
    required BranchKind kind,
    required LimitMode mode,
    required int? value,
    String? linked,
    MonthEndRule rule = MonthEndRule.reset,
    int alertAtBp = 8000,
  }) => _run(
    () => _branches.save(
      id: id,
      name: name,
      icon: icon,
      color: color,
      kind: kind,
      mode: mode,
      value: value,
      linked: linked,
      rule: rule,
      alertAtBp: alertAtBp,
    ),
  );
  Future<Result<void>> archive(String id, {bool archived = true}) =>
      _run(() => _branches.archive(id, archived: archived));
  Future<Result<void>> mapCategory(String category, String? branch) =>
      _run(() => _branches.mapCategory(category, branch));
}
