/// Enumerated database values and their stable SQLite representation.
abstract interface class DatabaseEnum {
  String get sqlValue;
}

enum ContainerType implements DatabaseEnum {
  cash('cash'),
  bank('bank'),
  card('card'),
  mobileWallet('mobile_wallet'),
  savings('savings'),
  other('other');

  const ContainerType(this.sqlValue);
  @override
  final String sqlValue;
}

enum EntryKind implements DatabaseEnum {
  opening('opening'),
  purchase('purchase'),
  income('income'),
  transferOut('transfer_out'),
  transferIn('transfer_in'),
  fee('fee'),
  adjustment('adjustment');

  const EntryKind(this.sqlValue);
  @override
  final String sqlValue;
}

enum ReconciliationReason implements DatabaseEnum {
  forgottenExpense('forgotten_expense'),
  fee('fee'),
  interest('interest'),
  lostFound('lost_found'),
  unknown('unknown'),
  checkedOk('checked_ok');

  const ReconciliationReason(this.sqlValue);
  @override
  final String sqlValue;
}

enum CategoryDirection implements DatabaseEnum {
  out('out'),
  incoming('in'),
  both('both');

  const CategoryDirection(this.sqlValue);
  @override
  final String sqlValue;
}

enum BranchKind implements DatabaseEnum {
  spend('spend'),
  save('save'),
  bills('bills'),
  debt('debt');

  const BranchKind(this.sqlValue);
  @override
  final String sqlValue;
}

enum LimitMode implements DatabaseEnum {
  percent('percent'),
  fixed('fixed'),
  remainder('remainder');

  const LimitMode(this.sqlValue);
  @override
  final String sqlValue;
}

enum MonthEndRule implements DatabaseEnum {
  reset('reset'),
  rollover('rollover'),
  moveToSavings('move_to_savings');

  const MonthEndRule(this.sqlValue);
  @override
  final String sqlValue;
}

enum PlanStatus implements DatabaseEnum {
  draft('draft'),
  active('active'),
  closed('closed');

  const PlanStatus(this.sqlValue);
  @override
  final String sqlValue;
}

enum IncomeDistribution implements DatabaseEnum {
  byPlan('by_plan'),
  singleBranch('single_branch');

  const IncomeDistribution(this.sqlValue);
  @override
  final String sqlValue;
}

enum ThemePreference implements DatabaseEnum {
  system('system'),
  light('light'),
  dark('dark'),
  midnightGold('midnight_gold');

  const ThemePreference(this.sqlValue);
  @override
  final String sqlValue;
}

enum NotificationEventType implements DatabaseEnum {
  branchAlertThreshold('branch_alert_threshold'),
  branchOverspent('branch_overspent'),
  containerRebalanceDue('container_rebalance_due'),
  planPeriodEnding('plan_period_ending'),
  planUnassignedIncome('plan_unassigned_income'),
  paydayReminder('payday_reminder');

  const NotificationEventType(this.sqlValue);
  @override
  final String sqlValue;
}
