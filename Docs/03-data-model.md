03: Data Model — Single Source of Truth

Document Control

Item	Value
Product	Rasīd
Role	Authoritative schema reference
Database engine	SQLite via Drift
Schema version	1
Money unit	Integer piastres (100 piastres = 1 EGP)
Percentage unit	Integer basis points (10,000 bp = 100%)
ID format	UUID v4 stored as TEXT
Timestamps	UTC, stored as INTEGER Unix milliseconds via Drift DateTimeColumn
Soft delete	Via deleted_at nullable timestamp on entries
Authority over conflicts	This file wins over all other docs except AGENTS.md

Rule for the agent: never add, rename or remove a column, table or constraint without first editing this file and incrementing the schema version. Every change requires a Drift migration and a migration test.

1. Money and Percentage Conventions

1.1 Money storage

All monetary amounts are stored as signed 64-bit integers representing piastres.

Human value	Stored value
1.00 EGP	100
125.50 EGP	12550
20,000.00 EGP	2000000
−85.00 EGP	−8500
0.01 EGP	1

Positive values represent money entering a container.
Negative values represent money leaving a container.

The sign is applied by the domain layer, not the form. A purchase form accepts a positive user input; the repository stores it as a negative amount.

1.2 Percentage storage

All percentages are stored as 64-bit integers representing basis points.

Human value	Stored value
25.00%	2500
20.00%	2000
10.00%	1000
80.00%	8000
100.00%	10000
0.01%	1

Percentage allocation arithmetic:
allocation = totalIncomePiastres * basisPoints ~/ 10000

Integer division rounds down. Leftover piastres are handled according to section 12 of this document.

1.3 Forbidden types

The following must never appear in schema definitions, migrations, DAOs, mappers or pure engines:

• REAL
• FLOAT
• DOUBLE
• Dart double or num for money
• Dart double for percentage

2. ID Convention

All primary keys are UUID v4 strings stored as TEXT.

id TEXT NOT NULL PRIMARY KEY
Foreign keys reference TEXT columns of the same name.

The domain layer generates IDs before writing. The database does not generate IDs. This guarantees that the application can build entities before persisting them and can reference an ID in a transaction before it is committed.

3. Timestamp Convention
All timestamp columns use Drift's DateTimeColumn, stored as INTEGER Unix milliseconds in UTC.

Column suffix	Meaning
_at	A moment in time, UTC
occurred_at	When the real-world event happened
created_at	When the application created the record
updated_at	When the record was last modified
deleted_at	When the record was soft-deleted; NULL means active
Copy table
Copy for Sheets
created_at and updated_at are set by the repository, never by forms.

occurred_at on entries is controlled by the user and defaults to the current local time converted to UTC at the moment of saving.
4. Table: containers
Represents a real-world location where money exists.
CREATE TABLE containers (
  id                   TEXT NOT NULL PRIMARY KEY,
  name                 TEXT NOT NULL,
  icon                 TEXT NOT NULL,
  color                TEXT NOT NULL,
  type                 TEXT NOT NULL,
  description          TEXT,
  currency             TEXT NOT NULL DEFAULT 'EGP',
  allow_negative       INTEGER NOT NULL DEFAULT 0,
  include_in_total     INTEGER NOT NULL DEFAULT 1,
  sort_order           INTEGER NOT NULL DEFAULT 0,
  cached_balance       INTEGER NOT NULL DEFAULT 0,
  is_archived          INTEGER NOT NULL DEFAULT 0,
  archived_at          INTEGER,
  last_reconciled_at   INTEGER,
  created_at           INTEGER NOT NULL,
  updated_at           INTEGER NOT NULL
);

Column definitions
| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| id | TEXT PK | No | — | UUID v4 |
| name | TEXT | No | — | Max 30 characters; unique among non-archived rows (enforced in repository) |
| icon | TEXT | No | — | Key from the application icon registry |
| color | TEXT | No | — | Hex colour string, e.g. #4CAF50 |
| type | TEXT | No | — | Enum: see section 4.1 |
| description | TEXT | Yes | NULL | Max 200 characters |
| currency | TEXT | No | EGP | ISO 4217 code; MVP uses EGP only |
| allow_negative | INTEGER | No | 0 | Boolean: 0 = false, 1 = true |
| include_in_total | INTEGER | No | 1 | Boolean: 0 = excluded from net-worth sum |
| sort_order | INTEGER | No | 0 | Home-screen drag order; lower = higher position |
| cached_balance | INTEGER | No | 0 | Speed cache only; must equal SUM(entries.amount) for active non-deleted entries |
| is_archived | INTEGER | No | 0 | Boolean: 0 = active, 1 = archived |
| archived_at | INTEGER | Yes | NULL | UTC timestamp set when archived |
| last_reconciled_at | INTEGER | Yes | NULL | UTC timestamp of the most recent reconciliation |
| created_at | INTEGER | No | — | UTC creation timestamp |
| updated_at | INTEGER | No | — | UTC last-updated timestamp |

4.1 Container type enum
| Value | Meaning |
| --- | --- |
| cash | Physical currency |
| bank | Bank or savings account |
| card | Debit or credit card |
| mobile_wallet | Vodafone Cash, digital wallet |
| savings | Dedicated savings pot |
| other | Any other store of value |

4.2 Container constraints and invariants
Active-name uniqueness: name must be unique among rows where is_archived = 0. Enforced by the repository before writing, not by a SQL unique constraint, because two archived containers may share a historical name.
Opening entry: exactly one entry of kind opening must exist for each container. Created atomically when the container is created.
Archived containers: may not receive or be the source of new entries. Enforced by the repository.
Cached balance: cached_balance must be recomputed in the same transaction as every entry write. It must never be written outside a transaction that also modifies entries.
Negative containers: when allow_negative = 0, no entry write that would result in cached_balance < 0 is permitted.
4.3 Indexes
sql
Copy
CREATE INDEX idx_containers_sort
  ON containers (is_archived, sort_order);

CREATE INDEX idx_containers_currency
  ON containers (currency, is_archived, include_in_total);
5. Table: entries
Every financial movement is a ledger entry. This is the core table of the application.
CREATE TABLE entries (
  id                   TEXT NOT NULL PRIMARY KEY,
  container_id         TEXT NOT NULL REFERENCES containers(id),
  kind                 TEXT NOT NULL,
  amount               INTEGER NOT NULL,
  title                TEXT NOT NULL,
  category_id          TEXT REFERENCES categories(id),
  branch_id            TEXT REFERENCES branches(id),
  plan_income_id       TEXT REFERENCES plan_incomes(id),
  note                 TEXT,
  occurred_at          INTEGER NOT NULL,
  transfer_group_id    TEXT,
  reconciliation_id    TEXT REFERENCES reconciliations(id),
  attachment_path      TEXT,
  created_at           INTEGER NOT NULL,
  updated_at           INTEGER NOT NULL,
  deleted_at           INTEGER
);

Column definitions
| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| id | TEXT PK | No | — | UUID v4 |
| container_id | TEXT FK | No | — | References containers.id |
| kind | TEXT | No | — | Enum: see section 5.1 |
| amount | INTEGER | No | — | Signed piastres. Negative = money out. Positive = money in |
| title | TEXT | No | — | Human-readable label; max 100 characters |
| category_id | TEXT FK | Yes | NULL | Optional category |
| branch_id | TEXT FK | Yes | NULL | NULL = Unplanned spending |
| plan_income_id | TEXT FK | Yes | NULL | Set only when this income entry is linked to a plan |
| note | TEXT | Yes | NULL | Optional longer note; max 500 characters |
| occurred_at | INTEGER | No | — | UTC timestamp of the real-world event |
| transfer_group_id | TEXT | Yes | NULL | UUID shared by both sides of a transfer; also includes the fee entry |
| reconciliation_id | TEXT FK | Yes | NULL | Set on adjustment entries created by a rebalance |
| attachment_path | TEXT | Yes | NULL | Local file path for a receipt photo; Phase 2 |
| created_at | INTEGER | No | — | UTC creation timestamp |
| updated_at | INTEGER | No | — | UTC last-updated timestamp |
| deleted_at | INTEGER | Yes | NULL | NULL = active; set = soft-deleted |

5.1 Entry kind enum
| Value | Sign | Meaning |
| --- | --- | --- |
| opening | Zero or positive or negative | The container's starting balance |
| purchase | Negative | Money spent from a container |
| income | Positive | Money received into a container |
| transfer_out | Negative | Source side of a transfer |
| transfer_in | Positive | Destination side of a transfer |
| fee | Negative | A service or transfer fee |
| adjustment | Either | A rebalance correction |

5.2 Entry constraints and invariants
Sign conventions: purchase, transfer_out and fee must have negative amounts. income and transfer_in must have positive amounts. opening and adjustment may be zero, positive or negative.
Soft delete: rows are never hard-deleted by normal user actions. Set deleted_at to the UTC deletion timestamp. All balance and branch queries must include WHERE deleted_at IS NULL.
Transfer integrity: transfer_out and transfer_in entries must share one transfer_group_id. Their unsigned amounts must be equal. The optional fee entry also carries the same transfer_group_id. Creating, editing or deleting one side must atomically update all entries in the group.
Opening entry: each container must have exactly one entry where kind = 'opening' and deleted_at IS NULL. This is created when the container is created and kept for the life of the container.
Archived container: entries against an archived container are allowed to exist for history but no new entries may be created.
Plan income link (feedback 09): the source is an income entry or an explicitly selected positive adjustment with a matching reconciliation, for the full amount, in the same period and container. Linking an existing untagged entry updates only the link and plan allocations. Detaching it preserves the original ledger row and reconciliation. No new money is posted. Because entries.plan_income_id and plan_incomes.entry_id reference each other, the repository generates both IDs first and runs PRAGMA defer_foreign_keys = ON inside the transaction so both rows can be inserted in either order.
Reconciliation link: reconciliation_id may only be set on entries where kind = 'adjustment' or kind = 'purchase' created by the rebalance flow.
Branch exclusion: transfer_in and transfer_out entries must not be tagged to a Spend, Bills or Debt branch. They may be tagged to a Save branch only when explicitly marked as a savings funding action.
Backdated entries: are permitted. The running-balance display must recalculate for all later entries of the same container by occurred_at.
5.3 Balance query
The authoritative balance for a container:

sql
Copy
SELECT COALESCE(SUM(amount), 0)
FROM entries
WHERE container_id = :containerId
  AND deleted_at IS NULL;
This query must always match containers.cached_balance. Any discrepancy is a critical defect.

5.4 Branch usage query (Spend, Bills, Debt)
Amount used by a branch during a plan period:

sql
Copy
SELECT COALESCE(SUM(-amount), 0)
FROM entries
WHERE branch_id = :branchId
  AND occurred_at >= :periodStartUtc
  AND occurred_at < :periodEndUtc
  AND deleted_at IS NULL
  AND kind IN ('purchase', 'fee', 'adjustment', 'income');
Purchases and fees are negative so their negation adds to the used amount. Income entries tagged to a Spend branch (refunds) are positive so their negation subtracts from used.

5.5 Branch funding query (Save)
Amount funded into a Save branch during a plan period:

sql
Copy
SELECT COALESCE(SUM(amount), 0)
FROM entries
WHERE branch_id = :branchId
  AND occurred_at >= :periodStartUtc
  AND occurred_at < :periodEndUtc
  AND deleted_at IS NULL
  AND kind = 'transfer_in';
5.6 Indexes
sql
Copy
CREATE INDEX idx_entries_container_occurred
  ON entries (container_id, occurred_at)
  WHERE deleted_at IS NULL;

CREATE INDEX idx_entries_branch_occurred
  ON entries (branch_id, occurred_at)
  WHERE deleted_at IS NULL;

CREATE INDEX idx_entries_transfer_group
  ON entries (transfer_group_id)
  WHERE transfer_group_id IS NOT NULL;

CREATE INDEX idx_entries_category_occurred
  ON entries (category_id, occurred_at)
  WHERE deleted_at IS NULL;

CREATE INDEX idx_entries_plan_income
  ON entries (plan_income_id)
  WHERE plan_income_id IS NOT NULL;

CREATE INDEX idx_entries_reconciliation
  ON entries (reconciliation_id)
  WHERE reconciliation_id IS NOT NULL;

CREATE INDEX idx_entries_occurred_all
  ON entries (occurred_at, id)
  WHERE deleted_at IS NULL;

CREATE INDEX idx_entries_deleted
  ON entries (deleted_at)
  WHERE deleted_at IS NOT NULL;
6. Table: reconciliations
Records one rebalance event: the comparison between the application balance and the real counted amount.

sql
Copy
CREATE TABLE reconciliations (
  id                TEXT NOT NULL PRIMARY KEY,
  container_id      TEXT NOT NULL REFERENCES containers(id),
  expected_balance  INTEGER NOT NULL,
  actual_balance    INTEGER NOT NULL,
  difference        INTEGER NOT NULL,
  reason            TEXT NOT NULL,
  note              TEXT,
  created_at        INTEGER NOT NULL
);
Column definitions
| Column | Type | Null | Notes |
| --- | --- | --- | --- |
| id | TEXT PK | No | UUID v4 |
| container_id | TEXT FK | No | References containers.id |
| expected_balance | INTEGER | No | Application balance immediately before the rebalance |
| actual_balance | INTEGER | No | Real amount entered by the user |
| difference | INTEGER | No | actual_balance - expected_balance; computed and stored by the repository |
| reason | TEXT | No | Enum: see section 6.1 |
| note | TEXT | Yes | Optional explanation |
| created_at | INTEGER | No | UTC timestamp of the rebalance |

6.1 Reconciliation reason enum
| Value | Meaning |
| --- | --- |
| forgotten_expense | A purchase was not logged |
| fee | A bank, card or wallet fee |
| interest | Interest earned or charged |
| lost_found | Cash lost or found |
| unknown | Reason is not known |
| checked_ok | Difference was zero; no money entry was created |

.2 Reconciliation constraints and invariants
Atomic creation: a reconciliation with a non-zero difference must be created in the same transaction as its adjustment or forgotten-purchase entry.
Zero difference: when difference = 0, the reason must be checked_ok and no entry is created.
Stored difference: difference is calculated by the repository inside the transaction, not trusted from the UI, because the balance may have changed between when the user viewed it and when they tapped Save.
Immutability: reconciliation records are not edited after creation.
6.3 Indexes
sql
Copy
CREATE INDEX idx_reconciliations_container_created
  ON reconciliations (container_id, created_at DESC);
7. Table: categories
Reusable expense or income categories that organise entries.

sql
Copy
CREATE TABLE categories (
  id           TEXT NOT NULL PRIMARY KEY,
  name         TEXT NOT NULL,
  icon         TEXT NOT NULL,
  color        TEXT NOT NULL,
  direction    TEXT NOT NULL DEFAULT 'both',
  sort_order   INTEGER NOT NULL DEFAULT 0,
  is_archived  INTEGER NOT NULL DEFAULT 0,
  created_at   INTEGER NOT NULL,
  updated_at   INTEGER NOT NULL
);
Column definitions
| Column | Type | Null | Notes |
| --- | --- | --- | --- |
| id | TEXT PK | No | UUID v4 |
| name | TEXT | No | Max 30 characters; unique among non-archived rows |
| icon | TEXT | No | Icon key |
| color | TEXT | No | Hex colour string |
| direction | TEXT | No | Enum: out, in, both; controls which forms show this category |
| sort_order | INTEGER | No | Display order |
| is_archived | INTEGER | No | 0 = active, 1 = archived |
| created_at | INTEGER | No | UTC creation timestamp |
| updated_at | INTEGER | No | UTC last-updated timestamp |

7.1 Seed categories
The migration must insert these defaults:
| Name | Direction | Icon key |
| --- | --- | --- |
| Food & Groceries | out | food |
| Transport | out | transport |
| Bills & Utilities | out | bills |
| Subscriptions | out | subscriptions |
| Shopping | out | shopping |
| Health | out | health |
| Entertainment | out | entertainment |
| Fees & Charges | out | fees |
| Salary | in | salary |
| Freelance | in | freelance |
| Transfer | both | transfer |
| Adjustment | both | adjustment |
| Other | both | other |

8. Table: branches
Reusable budget-purpose definitions used as templates for monthly plans.

sql
Copy
CREATE TABLE branches (
  id                   TEXT NOT NULL PRIMARY KEY,
  name                 TEXT NOT NULL,
  icon                 TEXT NOT NULL,
  color                TEXT NOT NULL,
  kind                 TEXT NOT NULL,
  limit_mode           TEXT NOT NULL,
  limit_value          INTEGER,
  linked_container_id  TEXT REFERENCES containers(id),
  month_end_rule       TEXT NOT NULL DEFAULT 'reset',
  alert_at_bp          INTEGER NOT NULL DEFAULT 8000,
  sort_order           INTEGER NOT NULL DEFAULT 0,
  is_archived          INTEGER NOT NULL DEFAULT 0,
  created_at           INTEGER NOT NULL,
  updated_at           INTEGER NOT NULL
);
Column definitions
Column	Type	Null	Notes
id	TEXT PK	No	UUID v4
name	TEXT	No	Max 25 characters; unique among non-archived rows
icon	TEXT	No	Icon key
color	TEXT	No	Hex colour string
kind	TEXT	No	Enum: see section 8.1
limit_mode	TEXT	No	Enum: see section 8.2
limit_value	INTEGER	Yes	Basis points when mode = percent; piastres when mode = fixed; NULL when mode = remainder
linked_container_id	TEXT FK	Yes	Optional; used by Save branches to identify where savings go
month_end_rule	TEXT	No	Enum: see section 8.3; default reset
alert_at_bp	INTEGER	No	Default 8000 (80%); basis points at which the alert fires
sort_order	INTEGER	No	Plan-screen display order
is_archived	INTEGER	No	0 = active, 1 = archived
created_at	INTEGER	No	UTC creation timestamp
updated_at	INTEGER	No	UTC last-updated timestamp

8.1 Branch kind enum
Value	Progress meaning
spend	Sum of purchases and fees minus refunds
save	Sum of transfer-in entries into the linked container
bills	Sum of purchases and fees; may include per-item checklist in Phase 2
debt	Sum of debt-payment transfers or purchases
Copy table
Copy for Sheets
8.2 Limit mode enum
Value	limit_value meaning
percent	Basis points of total plan income
fixed	Exact piastres
remainder	NULL; receives leftover after fixed and percent branches
Copy table
Copy for Sheets
8.3 Month-end rule enum
Value	Behaviour
reset	Leftover or overspend does not carry forward
rollover	Leftover carries forward as a positive carried_in in the next plan
move_to_savings	Leftover is transferred to the linked savings container as a funding action
Copy table
Copy for Sheets
Overspend handling:

Value	Behaviour
reset	Overspend is not deducted from the next period
rollover	Overspend carries forward as a negative carried_in, reducing next period's effective limit
move_to_savings	Overspend is not deducted; treated as reset for overspend
Copy table
Copy for Sheets
8.4 Branch constraints and invariants
Remainder uniqueness: only one branch with limit_mode = 'remainder' may exist within a single monthly plan. Enforced by the distribution engine and the plan repository.
Archived branches: archived branches are excluded from new plan templates but must remain linked in historical plan_branch_limits rows for history integrity.
Linked container: when linked_container_id is set, the referenced container must be active and of type savings or any type the user designates for savings. The repository validates this but does not enforce it via foreign-key action.
Alert threshold: alert_at_bp must be between 1 and 10000 inclusive.
8.5 Indexes
sql
Copy
CREATE INDEX idx_branches_sort
  ON branches (is_archived, sort_order);
9. Table: monthly_plans
One period's income plan. Each plan period is a date range determined by settings.month_start_day.

sql
Copy
CREATE TABLE monthly_plans (
  id             TEXT NOT NULL PRIMARY KEY,
  period_start   TEXT NOT NULL,
  period_end     TEXT NOT NULL,
  total_income   INTEGER NOT NULL DEFAULT 0,
  status         TEXT NOT NULL DEFAULT 'draft',
  closed_at      INTEGER,
  created_at     INTEGER NOT NULL,
  updated_at     INTEGER NOT NULL
);
Column definitions
Column	Type	Null	Notes
id	TEXT PK	No	UUID v4
period_start	TEXT	No	ISO 8601 local date, e.g. 2026-12-01; inclusive
period_end	TEXT	No	ISO 8601 local date, e.g. 2026-12-31; inclusive
total_income	INTEGER	No	Cached piastres sum of all linked plan_incomes; recomputed when plan incomes change
status	TEXT	No	Enum: see section 9.1
closed_at	INTEGER	Yes	UTC timestamp set when status becomes closed
created_at	INTEGER	No	UTC creation timestamp
updated_at	INTEGER	No	UTC last-updated timestamp
Copy table
Copy for Sheets
9.1 Plan status enum
Value	Meaning
draft	Being configured; not yet used for active monitoring
active	Current plan; spending is tracked against it
closed	Period has ended and month-end actions are confirmed
Copy table
Copy for Sheets
9.2 Plan period date format
period_start and period_end are stored as TEXT in YYYY-MM-DD format using the device's local calendar, not UTC timestamps. This avoids midnight-crossing ambiguity when determining which day an entry belongs to.

Plan membership of an entry is determined by:

code
Copy
entry.occurred_at (converted to local date) >= plan.period_start
AND
entry.occurred_at (converted to local date) <= plan.period_end
9.3 Plan constraints and invariants
One active plan: only one plan with status = 'active' may exist at any time. The repository must enforce this.
Non-overlapping periods: plan periods for the same status must not overlap. The repository validates this before creating or activating a plan.
Closed plans are read-only for limits: plan_branch_limits rows for a closed plan must not be edited. Historical entries may still exist in those periods.
Total income: total_income is the cached sum of all plan_incomes.amount where distribution = 'by_plan', plus single-branch incomes that are still counted toward the total. It is recomputed inside the same transaction as every plan-income change.
9.4 Indexes
sql
Copy
CREATE UNIQUE INDEX idx_monthly_plans_period
  ON monthly_plans (period_start, period_end);

CREATE INDEX idx_monthly_plans_status
  ON monthly_plans (status);
10. Table: plan_branch_limits
A snapshot of one branch's allocation rule and computed limit for one monthly plan.

sql
Copy
CREATE TABLE plan_branch_limits (
  id               TEXT NOT NULL PRIMARY KEY,
  plan_id          TEXT NOT NULL REFERENCES monthly_plans(id),
  branch_id        TEXT NOT NULL REFERENCES branches(id),
  sort_order       INTEGER NOT NULL DEFAULT 0,
  limit_mode       TEXT NOT NULL,
  limit_value      INTEGER,
  computed_limit   INTEGER NOT NULL DEFAULT 0,
  carried_in       INTEGER NOT NULL DEFAULT 0,
  effective_limit  INTEGER NOT NULL DEFAULT 0,
  created_at       INTEGER NOT NULL,
  updated_at       INTEGER NOT NULL
);
Column definitions
Column	Type	Null	Notes
id	TEXT PK	No	UUID v4
plan_id	TEXT FK	No	References monthly_plans.id
branch_id	TEXT FK	No	References branches.id
sort_order	INTEGER	No	Copied from the branch at plan creation; may differ from the current branch order
limit_mode	TEXT	No	Snapshot of branches.limit_mode at the time of plan creation
limit_value	INTEGER	Yes	Snapshot of branches.limit_value; may be edited for this period without affecting the branch template
computed_limit	INTEGER	No	Engine result in piastres; recomputed whenever plan income or this row's limit changes
carried_in	INTEGER	No	Piastres carried from the previous period: positive = rollover credit, negative = overspend debit; 0 = no carry
effective_limit	INTEGER	No	computed_limit + carried_in; recomputed whenever either source changes
created_at	INTEGER	No	UTC creation timestamp
updated_at	INTEGER	No	UTC last-updated timestamp
Copy table
Copy for Sheets
10.1 Plan branch limit constraints and invariants
Unique branch per plan: each (plan_id, branch_id) pair must be unique.
Remainder uniqueness: the engine must reject a plan containing more than one row with limit_mode = 'remainder'.
Effective limit: effective_limit = computed_limit + carried_in. Recomputed inside the same transaction as any change to computed_limit or carried_in.
Snapshot independence: changing a branch template must not rewrite plan_branch_limits rows for closed plans. The agent must check plan status before updating limits.
Computed limit recomputation order: when plan income changes, recompute in this order: fixed rows first, percentage rows second, remainder row last.
10.2 Indexes
sql
Copy
CREATE UNIQUE INDEX idx_plan_branch_limits_unique
  ON plan_branch_limits (plan_id, branch_id);

CREATE INDEX idx_plan_branch_limits_plan
  ON plan_branch_limits (plan_id, sort_order);
11. Table: plan_incomes
Links a real income entry or a confirmed positive reconciliation adjustment in a container to a monthly plan and records how the income should be distributed.

sql
Copy
CREATE TABLE plan_incomes (
  id                 TEXT NOT NULL PRIMARY KEY,
  plan_id            TEXT NOT NULL REFERENCES monthly_plans(id),
  entry_id           TEXT NOT NULL REFERENCES entries(id),
  amount             INTEGER NOT NULL,
  distribution       TEXT NOT NULL DEFAULT 'by_plan',
  target_branch_id   TEXT REFERENCES branches(id),
  created_at         INTEGER NOT NULL
);
Column definitions
Column	Type	Null	Notes
id	TEXT PK	No	UUID v4
plan_id	TEXT FK	No	References monthly_plans.id
entry_id	TEXT FK	No	References entries.id; the real income entry in the container
amount	INTEGER	No	Positive piastres; copied from the income entry at link time
distribution	TEXT	No	Enum: see section 11.1
target_branch_id	TEXT FK	Yes	Only when distribution = 'single_branch'
created_at	INTEGER	No	UTC creation timestamp
Copy table
Copy for Sheets
11.1 Distribution enum
Value	Meaning
by_plan	Grows total_income and recalculates percentage and remainder limits
single_branch	Funds only target_branch_id; does not change other branch limits
Copy table
Copy for Sheets
11.2 Plan income constraints and invariants
Atomic creation: adding plan income must atomically create the real income entry in the container and the plan_incomes row, then recompute the plan's total_income and affected plan_branch_limits. Because entries.plan_income_id and plan_incomes.entry_id reference each other, the repository generates both entry and plan_income IDs first and runs PRAGMA defer_foreign_keys = ON inside the transaction.
Amount copy: plan_incomes.amount is copied from the entry at the time of linking. It is not dynamically read from the entry. If the entry is later edited, the plan repository must detect and recompute.
Single-branch target: when distribution = 'single_branch', target_branch_id must not be NULL.
By-plan target: when distribution = 'by_plan', target_branch_id must be NULL.
11.3 Indexes
sql
Copy
CREATE UNIQUE INDEX idx_plan_incomes_entry
  ON plan_incomes (entry_id);

CREATE INDEX idx_plan_incomes_plan
  ON plan_incomes (plan_id);
12. Table: category_branch_map
Provides a default branch suggestion when a user selects a category in the entry form.

sql
Copy
CREATE TABLE category_branch_map (
  category_id   TEXT NOT NULL PRIMARY KEY REFERENCES categories(id),
  branch_id     TEXT NOT NULL REFERENCES branches(id),
  updated_at    INTEGER NOT NULL
);
Column definitions
Column	Type	Null	Notes
category_id	TEXT PK FK	No	References categories.id; one default branch per category
branch_id	TEXT FK	No	References branches.id
updated_at	INTEGER	No	UTC last-updated timestamp
Copy table
Copy for Sheets
12.1 Map constraints and invariants
Suggestion only: this map provides a default suggestion. The user may always override the branch before saving.
Archived branch: if the mapped branch is archived, the entry form should treat it as if no suggestion exists.
Seed data: the migration should populate the map with sensible defaults aligned to the seed categories from section 7.1.
12.2 Seed map
Category	Default branch
Food & Groceries	Food (seed branch; see section 12.3)
Transport	Transport
Bills & Utilities	Bills
Subscriptions	Subscriptions
Shopping	Spending
Health	Spending
Entertainment	Fun
Fees & Charges	Spending
Salary	(income; no Spend branch)
Freelance	(income; no Spend branch)
Transfer	(no branch)
Adjustment	(no branch)
Other	(no branch)
Copy table
Copy for Sheets
12.3 Seed branches
The migration should insert these example branches as a starting template. The user may rename, reorder, archive or replace them.

Name	Kind	Mode	Value
Savings	save	percent	2000 (20%)
Rent	bills	fixed	0
Bills	bills	fixed	0
Subscriptions	bills	fixed	0
Food	spend	percent	2500 (25%)
Transport	spend	percent	1000 (10%)
Spending	spend	percent	1500 (15%)
Fun	spend	remainder	NULL
Copy table
Copy for Sheets
The seed limit_value for fixed branches is 0 because the actual value is personal. The editor shows a value of 0 as "Set amount", and the user completes it in their first plan setup.

13. Table: settings
A single-row application configuration table.

sql
Copy
CREATE TABLE settings (
  id                         INTEGER NOT NULL PRIMARY KEY DEFAULT 1,
  default_currency           TEXT NOT NULL DEFAULT 'EGP',
  month_start_day            INTEGER NOT NULL DEFAULT 1,
  rebalance_reminder_days    INTEGER NOT NULL DEFAULT 14,
  hide_balances              INTEGER NOT NULL DEFAULT 0,
  lock_enabled               INTEGER NOT NULL DEFAULT 0,
  theme_mode                 TEXT NOT NULL DEFAULT 'dark',
  updated_at                 INTEGER NOT NULL
);
Column definitions
Column	Type	Null	Notes
id	INTEGER PK	No	Always 1; enforced at repository level
default_currency	TEXT	No	ISO 4217 code; default EGP
month_start_day	INTEGER	No	1 through 28; the day of the month on which plan periods begin
rebalance_reminder_days	INTEGER	No	Days before showing the rebalance-due badge; default 14
hide_balances	INTEGER	No	Boolean: 1 = hide all balances behind obscured text
lock_enabled	INTEGER	No	Boolean: 1 = require PIN or biometric after launch or background timeout
theme_mode	TEXT	No	Enum: system, light, dark, midnight_gold; default dark
updated_at	INTEGER	No	UTC last-updated timestamp
Copy table
Copy for Sheets
13.1 Settings constraints and invariants
Single row: the repository must ensure the row with id = 1 is inserted by migration and never deleted.
Month start day range: month_start_day must be between 1 and 28 inclusive. 29, 30 and 31 are excluded to avoid ambiguity in February and other short months.
Lock configuration: lock_enabled = 1 stores only the preference. PIN hashes and biometric tokens are stored in platform secure storage, not in this table.
Existing plans: changing month_start_day affects only newly created plans. All existing plan periods retain their stored period_start and period_end values.
14. Table: notification_events
Tracks which notifications have already been sent to prevent duplicates across app restarts.

sql
Copy
CREATE TABLE notification_events (
  id              TEXT NOT NULL PRIMARY KEY,
  event_type      TEXT NOT NULL,
  branch_id       TEXT REFERENCES branches(id),
  plan_id         TEXT REFERENCES monthly_plans(id),
  container_id    TEXT REFERENCES containers(id),
  fired_at        INTEGER NOT NULL
);
Column definitions
Column	Type	Null	Notes
id	TEXT PK	No	UUID v4
event_type	TEXT	No	Enum: see section 14.1
branch_id	TEXT FK	Yes	Set for branch-related events
plan_id	TEXT FK	Yes	Set for plan-related events
container_id	TEXT FK	Yes	Set for container-related events
fired_at	INTEGER	No	UTC timestamp when the notification was sent
Copy table
Copy for Sheets
14.1 Notification event type enum
Value	Fires when
branch_alert_threshold	Branch usage first crosses alert_at_bp in a plan period
branch_overspent	Branch usage first exceeds 100% in a plan period
container_rebalance_due	Container has not been rebalanced within the reminder interval
plan_period_ending	Three days remain in the active plan period
plan_unassigned_income	Significant unassigned income exists near period end
payday_reminder	Configured payday reminder date arrived
Copy table
Copy for Sheets
14.2 Notification deduplication rule
Before scheduling a notification of type branch_alert_threshold or branch_overspent, the application queries:

sql
Copy
SELECT COUNT(*) FROM notification_events
WHERE event_type = :type
  AND branch_id = :branchId
  AND plan_id = :planId;
If the count is greater than zero, the notification is not sent again.

This prevents duplicate alerts when the user edits a past entry that temporarily changes branch progress.

14.3 Cleanup rule
Notification events for closed plans may be pruned. Keep at least the most recent two closed plans for review. Pruning is not required for the MVP and must not remove active-plan events.

14.4 Indexes
sql
Copy
CREATE INDEX idx_notification_events_lookup
  ON notification_events (event_type, plan_id, branch_id);

CREATE INDEX idx_notification_events_container
  ON notification_events (event_type, container_id);
15. Rounding and Remainder Allocation
When the distribution engine allocates piastres across branches, rounding must follow these rules precisely.

15.1 Per-branch rounding
Each percentage branch allocation uses integer division:

code
Copy
branchAllocation = totalIncomePiastres * basisPoints ~/ 10000
This rounds down. The sum of all percentage-branch allocations may be slightly less than their proportional share of income due to rounding.

15.2 Remainder handling
When a remainder branch exists, it receives:

Text
Copy
remainderAllocation = totalIncomePiastres

sum(all fixed branch allocations)
sum(all percentage branch allocations)
This guarantees:

code
Copy
sum(all computed_limits) == totalIncomePiastres
No piastre is ever lost when a remainder branch is present.

15.3 No remainder branch
When no remainder branch exists:

Text
Copy
unassignedAmount = totalIncomePiastres

sum(all fixed branch allocations)
sum(all percentage branch allocations)
The engine returns unassignedAmount for display. The plan repository stores it as an observable value. If it is non-zero, the Plan screen shows an "Unassigned: X EGP" chip.

15.4 Over-allocation detection
Before writing any limits, the engine must check:

code
Copy
sum(fixed allocations) + sum(percentage allocations) > totalIncomePiastres
If true, return a typed failure containing the exact overage in piastres. No limits are written.

16. Running Balance Calculation
The running balance for a container log entry is the cumulative sum of all active entries ordered by occurred_at, then by id as a tiebreaker for entries at exactly the same millisecond.

sql
Copy
SELECT
  e.id,
  e.occurred_at,
  e.amount,
  SUM(e.amount) OVER (
    PARTITION BY e.container_id
    ORDER BY e.occurred_at ASC, e.id ASC
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS running_balance
FROM entries e
WHERE e.container_id = :containerId
  AND e.deleted_at IS NULL
ORDER BY e.occurred_at DESC, e.id DESC;
SQLite supports window functions since version 3.25.0, which is bundled with sqlite3_flutter_libs. The agent must confirm the minimum SQLite version in ticket A3.

If the target device runs a SQLite version that does not support window functions, fall back to a correlated subquery. Document this fallback in docs/PROGRESS.md.

17. Database Integrity Checks
The following checks must run in development builds when the application starts and after every test-suite run.

They must not run in release builds.

17.1 Balance integrity check
sql
Copy
SELECT
  c.id,
  c.name,
  c.cached_balance AS cached,
  COALESCE(SUM(e.amount), 0) AS derived
FROM containers c
LEFT JOIN entries e
  ON e.container_id = c.id
  AND e.deleted_at IS NULL
GROUP BY c.id
HAVING cached != derived;
Any row returned by this query is a critical defect. Log the container name, the cached value and the derived value, then throw a development assertion.

17.2 Opening entry check
sql
Copy
SELECT c.id, COUNT(e.id) AS opening_count
FROM containers c
LEFT JOIN entries e
  ON e.container_id = c.id
  AND e.kind = 'opening'
  AND e.deleted_at IS NULL
GROUP BY c.id
HAVING opening_count != 1;
Any row returned means a container has zero or more than one opening entry. This is a critical defect.

17.3 Transfer integrity check
sql
Copy
SELECT transfer_group_id, COUNT(*) AS side_count
FROM entries
WHERE transfer_group_id IS NOT NULL
  AND kind IN ('transfer_out', 'transfer_in')
  AND deleted_at IS NULL
GROUP BY transfer_group_id
HAVING side_count != 2;
Any group with a side count other than 2 is a critical defect.

17.4 Plan limit integrity check
For each active plan, run the distribution engine with the stored branch rules and compare against stored computed_limit values. Any discrepancy must be logged as a development warning.

18. Migration Architecture
18.1 Version tracking
Drift manages schema versions. The initial version is 1.

The agent must increment the Drift schema version for every table change and provide an explicit migration.

dart
Copy
@DriftDatabase(tables: [...])
class AppDatabase extends _$AppDatabase {
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seedInitialData();
    },
    onUpgrade: (m, from, to) async {
      // Explicit migrations go here as version increases.
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
      if (kDebugMode) {
        await _runIntegrityChecks();
      }
    },
  );
}
18.2 Migration rules
Never drop a table that holds user financial data.
Never recreate a user-data table as a migration shortcut.
Never convert money values through floating-point.
Never change the sign convention of existing data.
Add columns as nullable or with defaults so old rows remain valid.
Rename via add column, copy, verify, then remove old column across two versions if needed.
Write a migration test before writing the migration.
18.3 Seed data
Insert seed data only during onCreate. Never re-insert seed data during onUpgrade.

Seed data to insert in version 1:

The settings row (id = 1) with all defaults.
The seed categories from section 7.1.
The seed branches from section 12.3.
The seed category_branch_map rows from section 12.2 for categories that have a default branch.
19. Backup Record Inclusion
The backup export must include every row from these tables:

Table	Include all rows	Notes
containers	Yes	Including archived
entries	Yes	Including soft-deleted
reconciliations	Yes	
categories	Yes	Including archived
branches	Yes	Including archived
monthly_plans	Yes	
plan_branch_limits	Yes	
plan_incomes	Yes	
category_branch_map	Yes	
settings	Yes	Only the single row
notification_events	No	Regenerated on restore
Copy table
Copy for Sheets
Soft-deleted entries are included so that the restored database is completely equivalent.

Notification events are excluded because they represent past device-local alerts and must not carry over to a restore on a different device or clean install.

19.1 Foreign key restore order
Preferred insert order (not a guarantee, because entries references reconciliations and plan_incomes while plan_incomes references entries; the backup import repository must run PRAGMA defer_foreign_keys = ON inside the import transaction):

settings
categories
containers
branches
entries
reconciliations
monthly_plans
plan_branch_limits
plan_incomes
category_branch_map
20. Full Schema Summary
Table	Primary key	Soft delete	Money columns	Percent columns
containers	id TEXT	No (is_archived)	cached_balance	—
entries	id TEXT	Yes (deleted_at)	amount	—
reconciliations	id TEXT	No	expected_balance, actual_balance, difference	—
categories	id TEXT	No (is_archived)	—	—
branches	id TEXT	No (is_archived)	limit_value (when fixed)	limit_value (when percent), alert_at_bp
monthly_plans	id TEXT	No (status)	total_income	—
plan_branch_limits	id TEXT	No	limit_value (when fixed), computed_limit, carried_in, effective_limit	limit_value (when percent)
plan_incomes	id TEXT	No	amount	—
category_branch_map	category_id TEXT	No	—	—
settings	id INTEGER	No	—	—
notification_events	id TEXT	No	—	—
Copy table
Copy for Sheets
21. Schema Version History
Version	Date	Changes
1	2026-12-05	Initial schema: all tables above
Copy table
Copy for Sheets
Every future schema change must add a row to this table as part of the ticket.

22. Next Step
Use this schema to implement the Drift table declarations in lib/data/database/tables/. Every column name, type, nullability and constraint must match this document exactly. After implementing the tables, write the integrity check queries from section 17 and confirm they pass on a freshly seeded database.


## Schema 2 — Phase C (supersedes the v1 limit and source definitions above)

Each plan_branch_limits row owns the branch presentation and lifecycle settings in addition to its existing order and allocation rule. Required TEXT columns name, icon, color, kind and month_end_rule, required INTEGER alert_at_bp (1..10000), nullable TEXT linked_container_id references containers.id. Same value domains as branches. The original branch_id still identifies the ledger association. Closed limits are immutable. No change to monetary calculations or savings interpretation in this version.

Upgrade 1 → 2 adds columns only. In one transaction copy settings by branch_id from the surviving library definition, verify coverage and foreign keys. Older edits that v1 never retained cannot be reconstructed. Backup format 1 includes appSchemaVersion 2. Accept schema 1 through an explicit old-column reader plus the same backfill in validation and restore. Reject unsupported versions before replacement.

Copying a period creates or populates an explicitly chosen editable draft with independent limits and policy settings. Never import the source income, entries, computed usage, carry or status. Existing target financial associations must be preserved or the operation rejected. Periods never overlap. Income sources may originate within the destination period or its immediately preceding monthly window with the same start day. A new link remains unique and the ledger date stays the actual posting date. Category IDs and historical mapping rows remain stored for compatibility. Branch selection is explicit.

## Schema 3 — Phase D

Non-destructive Drift additions only. monthly_plans.rules_version INTEGER NOT NULL DEFAULT 1 keeps all existing periods on transfer-based saving and advisory limits. Newly created plans explicitly use 2. plan_branch_limits.schedule TEXT NOT NULL DEFAULT '[]' stores period-owned JSON definitions (stable id, name, amount in piastres, anchor date, interval in months, optional reminder and per-period exception). Occurrences are derived from the anchor rather than advancing a clamped date. plan_branch_limits.sum_items INTEGER NOT NULL DEFAULT 0 selects the derived fixed target. entries.coverage TEXT NOT NULL DEFAULT '{}' maps donor branch IDs to positive integer piastres for that purchase or fee. Empty donor key denotes explicitly assigned free budget. entries.installment TEXT NULL associates one payment with one scheduled occurrence. Entry ID is the identity of the payment and its coverage. Soft deletion, editing and restoration change both in a single transaction. No wallet movement for a budget reassignment. Original effective_limit remains the base plus carry. Live ceiling adds incoming and subtracts outgoing coverage. Retention uses the original funded target as denominator.

Backups accept schema 1, 2 or 3 with strict per-version column lists. Restore into scratch first. Existing plans retain their version when closed, copied plans receive fresh occurrences and no payments or coverage.

- entries.item_extra stores an explicitly approved increase to one occurrence in piastres. It is reversed with the linked purchase, never copied with the recurring schedule.

## Schema 4 — Phase E

monthly_plans.closing_report TEXT NULL stores a versioned immutable close snapshot including the ledger references, plan identity, income, historical totals and choices. Closed periods from 1–3 keep null and remain readable. plan_branch_limits.carry_spec TEXT NULL links a single destination to the adjacent source plan and branch, policy, prior amount, income basis and outstanding occurrences. One source decision per branch. Reuse carried_in only for funded cash. New-income obligations enter distribution before remainder and never change the copied template. Copying a plan drops carry and old payments. Prior dues consume the carry allocation oldest first. No wallet write on close. Existing plans and backups gain nullable fields only.
