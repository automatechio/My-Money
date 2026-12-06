const databaseIndexes = <String>[
  r'''CREATE INDEX idx_containers_sort
  ON containers (is_archived, sort_order);''',
  r'''CREATE INDEX idx_containers_currency
  ON containers (currency, is_archived, include_in_total);''',
  r'''CREATE INDEX idx_entries_container_occurred
  ON entries (container_id, occurred_at)
  WHERE deleted_at IS NULL;''',
  r'''CREATE INDEX idx_entries_branch_occurred
  ON entries (branch_id, occurred_at)
  WHERE deleted_at IS NULL;''',
  r'''CREATE INDEX idx_entries_transfer_group
  ON entries (transfer_group_id)
  WHERE transfer_group_id IS NOT NULL;''',
  r'''CREATE INDEX idx_entries_category_occurred
  ON entries (category_id, occurred_at)
  WHERE deleted_at IS NULL;''',
  r'''CREATE INDEX idx_entries_plan_income
  ON entries (plan_income_id)
  WHERE plan_income_id IS NOT NULL;''',
  r'''CREATE INDEX idx_entries_reconciliation
  ON entries (reconciliation_id)
  WHERE reconciliation_id IS NOT NULL;''',
  r'''CREATE INDEX idx_entries_occurred_all
  ON entries (occurred_at, id)
  WHERE deleted_at IS NULL;''',
  r'''CREATE INDEX idx_entries_deleted
  ON entries (deleted_at)
  WHERE deleted_at IS NOT NULL;''',
  r'''CREATE INDEX idx_reconciliations_container_created
  ON reconciliations (container_id, created_at DESC);''',
  r'''CREATE INDEX idx_branches_sort
  ON branches (is_archived, sort_order);''',
  r'''CREATE UNIQUE INDEX idx_monthly_plans_period
  ON monthly_plans (period_start, period_end);''',
  r'''CREATE INDEX idx_monthly_plans_status
  ON monthly_plans (status);''',
  r'''CREATE UNIQUE INDEX idx_plan_branch_limits_unique
  ON plan_branch_limits (plan_id, branch_id);''',
  r'''CREATE INDEX idx_plan_branch_limits_plan
  ON plan_branch_limits (plan_id, sort_order);''',
  r'''CREATE UNIQUE INDEX idx_plan_incomes_entry
  ON plan_incomes (entry_id);''',
  r'''CREATE INDEX idx_plan_incomes_plan
  ON plan_incomes (plan_id);''',
  r'''CREATE INDEX idx_notification_events_lookup
  ON notification_events (event_type, plan_id, branch_id);''',
  r'''CREATE INDEX idx_notification_events_container
  ON notification_events (event_type, container_id);''',
];
