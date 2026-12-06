02: Application Architecture

Document Control

Item	Value
Product	Rasīd
Architecture	Offline-first, layered, feature-first
Client framework	Flutter
Local database	SQLite through Drift
State management	Riverpod
Navigation	go_router
Primary platform	Android
Source of product truth	docs/01-prd.md
Source of schema truth	docs/03-data-model.md
Source of coding rules	docs/06-coding-standards.md

1. Architecture Summary

Rasīd is a local-first Flutter application with no server dependency in the MVP. SQLite is the durable source of truth, and every balance is derived from ledger entries.

The application is divided into presentation, application, domain and data layers. Screens cannot query Drift directly. Controllers coordinate user actions, repositories enforce business rules and database transactions, and DAOs contain storage queries.

Money calculations and monthly-plan calculations use pure Dart with integer piastres and basis points. Core financial logic must remain independent of Flutter, Riverpod and Drift so it can be tested exhaustively.

The architecture favours correctness and maintainability over unnecessary abstraction. It must support thousands of entries without loading the whole ledger into memory.

2. Architecture Goals

The architecture must guarantee:

1. Ledger integrity: every displayed balance can be reconstructed from entries.
2. Atomic financial operations: multi-row operations either complete fully or leave no changes.
3. Integer money: no floating-point arithmetic is used for amounts or percentages.
4. Offline operation: all MVP functionality works without a network connection.
5. Reactive updates: saved entries immediately update balances, activity and plan progress.
6. Fast interaction: common actions require minimal navigation and database work.
7. Testable rules: financial calculations run in pure Dart where possible.
8. Safe evolution: schema migrations preserve existing user data.
9. Clear ownership: each layer has a defined role and dependency direction.
10. AI-agent readability: files, features and responsibilities are predictable.

3. Architectural Style

Rasīd uses a feature-first layered architecture.

Presentation
  Screens, widgets, view state
        |
        v
Application
  Riverpod controllers, commands, orchestration
        |
        v
Domain
  Entities, value objects, policies, pure engines, failures
        |
        v
Data
  Repository implementations, Drift DAOs, SQLite

Cross-cutting infrastructure supports all layers:

Core
  Money, result types, clocks, date helpers, formatting contracts,
  application strings, theme tokens and identifiers

Dependency direction

Dependencies point inward:

• Presentation may depend on application and domain.
• Application may depend on domain and repository contracts.
• Data implements repository contracts and depends on Drift.
• Domain must not depend on Flutter, Drift, Riverpod or platform APIs.
• Core financial value objects must remain pure Dart.

Pragmatic boundary

The project does not need one interface and implementation for every small class. Add boundaries where they protect:

• Financial calculations
• Database access
• Platform services
• Security
• Notifications
• Backup and restore
• Time-dependent behaviour

Do not create empty abstractions that only forward calls without enforcing a rule or improving testability.

4. High-Level Runtime Flow

4.1 Read flow

SQLite change
  -> Drift watched query
    -> Repository stream
      -> Riverpod controller/provider
        -> Immutable screen state
          -> Widget rebuilds only the affected area

Example:

Purchase saved
  -> entries row inserted
  -> container cached balance recomputed in the transaction
  -> container stream emits
  -> Home container card updates
  -> branch-progress query emits
  -> Plan branch card updates
  -> Activity query emits
  -> new activity row appears

No screen should manually request refresh after a successful financial write when an existing Drift stream can deliver the update.

4.2 Write flow

User action
  -> Screen validates presentation-level input
  -> Controller creates a typed command
  -> Repository validates business rules
  -> Repository opens database transaction
  -> DAO performs writes
  -> Repository verifies/recomputes derived cache
  -> Transaction commits
  -> Controller returns success or typed failure
  -> Streams update the UI

4.3 Failure flow

Expected failures return a typed Result<T>:

Insufficient funds
Duplicate active container name
Archived container
Invalid transfer pair
Plan over-allocation
Invalid backup

Unexpected programming or storage failures may be caught at the application boundary and converted into a safe generic failure for the UI. Financial details must not be printed in release logs.

5. Project Structure

lib/
  main.dart
  app.dart

  core/
    constants/
      app_constants.dart
    date/
      app_clock.dart
      plan_period_calculator.dart
    errors/
      app_failure.dart
      failure_message_mapper.dart
    extensions/
    formatting/
      date_formatter.dart
      money_formatter.dart
    ids/
      id_generator.dart
    logging/
      app_logger.dart
    money/
      money.dart
      basis_points.dart
    result/
      result.dart
    strings/
      app_strings.dart
    theme/
      app_colors.dart
      app_spacing.dart
      app_text_styles.dart
      app_theme.dart

  domain/
    entities/
      money_container.dart
      ledger_entry.dart
      reconciliation.dart
      category.dart
      branch.dart
      monthly_plan.dart
      plan_branch_limit.dart
      plan_income.dart
    enums/
      container_type.dart
      entry_kind.dart
      branch_kind.dart
      limit_mode.dart
      month_end_rule.dart
      plan_status.dart
      reconciliation_reason.dart
    commands/
      create_container_command.dart
      save_entry_command.dart
      create_transfer_command.dart
      reconcile_container_command.dart
      distribute_income_command.dart
    engine/
      distribution_engine.dart
      branch_progress.dart
      running_balance_calculator.dart
    policies/
      container_balance_policy.dart
      plan_activation_policy.dart
      transfer_policy.dart
    repositories/
      container_repository.dart
      entry_repository.dart
      transfer_repository.dart
      reconciliation_repository.dart
      branch_repository.dart
      plan_repository.dart
      settings_repository.dart
      backup_repository.dart

  data/
    database/
      app_database.dart
      connection/
        database_connection.dart
      converters/
      tables/
        containers_table.dart
        entries_table.dart
        reconciliations_table.dart
        categories_table.dart
        branches_table.dart
        monthly_plans_table.dart
        plan_branch_limits_table.dart
        plan_incomes_table.dart
        category_branch_map_table.dart
        settings_table.dart
        notification_events_table.dart
      daos/
        containers_dao.dart
        entries_dao.dart
        transfers_dao.dart
        reconciliations_dao.dart
        categories_dao.dart
        branches_dao.dart
        plans_dao.dart
        settings_dao.dart
        backup_dao.dart
      migrations/
        migration_v1.dart
        migration_test_helper.dart
    mappers/
      container_mapper.dart
      entry_mapper.dart
      plan_mapper.dart
    repositories/
      drift_container_repository.dart
      drift_entry_repository.dart
      drift_transfer_repository.dart
      drift_reconciliation_repository.dart
      drift_branch_repository.dart
      drift_plan_repository.dart
      drift_settings_repository.dart
      json_backup_repository.dart

  application/
    providers/
      database_providers.dart
      repository_providers.dart
      service_providers.dart
    services/
      app_lock_service.dart
      biometric_service.dart
      local_notification_service.dart
      backup_file_service.dart

  features/
    shell/
      presentation/
        app_shell.dart
        quick_action_sheet.dart
    home/
      application/
        home_controller.dart
        home_state.dart
      presentation/
        home_screen.dart
        widgets/
    containers/
      application/
        container_detail_controller.dart
        container_form_controller.dart
      presentation/
        container_detail_screen.dart
        container_form_screen.dart
        archived_containers_screen.dart
        widgets/
    entries/
      application/
        entry_form_controller.dart
      presentation/
        entry_form_screen.dart
        entry_detail_screen.dart
        widgets/
    transfers/
      application/
        transfer_form_controller.dart
      presentation/
        transfer_form_screen.dart
    rebalance/
      application/
        rebalance_controller.dart
      presentation/
        rebalance_screen.dart
        reconciliation_history_screen.dart
    plan/
      application/
        plan_controller.dart
        plan_setup_controller.dart
      presentation/
        plan_screen.dart
        plan_setup_screen.dart
        widgets/
    branches/
      application/
        branch_detail_controller.dart
        branch_form_controller.dart
      presentation/
        branch_detail_screen.dart
        branch_form_screen.dart
        widgets/
    activity/
      application/
        activity_controller.dart
        activity_filters.dart
        activity_state.dart
      presentation/
        activity_screen.dart
        widgets/
    settings/
      application/
        settings_controller.dart
      presentation/
        settings_screen.dart
        security_settings_screen.dart
        backup_screen.dart
        category_settings_screen.dart

  navigation/
    app_router.dart
    route_names.dart
    route_guards.dart

  shared/
    presentation/
      widgets/
        app_scaffold.dart
        amount_keypad.dart
        money_text.dart
        empty_state.dart
        error_state.dart
        loading_overlay.dart
        confirmation_sheet.dart
        icon_color_picker.dart
        progress_bar_with_pace.dart
        budget_donut.dart
        savings_progress.dart

test/
  core/
  domain/
    engine/
    policies/
  data/
    database/
    repositories/
  features/
  integration/
  fixtures/

Naming clarification

The product term remains Container. The Dart domain entity should be named MoneyContainer to avoid confusion with Flutter’s built-in Container widget.

Drift-generated classes should use explicit names such as:

• ContainerRecord
• EntryRecord
• BranchRecord
• MonthlyPlanRecord

This prevents database records, domain entities and widgets from sharing ambiguous names.

6. Layer Responsibilities

6.1 Presentation Layer

The presentation layer contains:

• Screens
• Reusable widgets
• Form fields
• Visual validation
• Loading, empty and error states
• Navigation triggers
• Accessibility semantics

It may:

• Format values already supplied by state
• Perform immediate form validation, such as required fields
• Display confirmation sheets
• Send user intent to a controller

It must not:

• Import Drift
• Execute SQL
• Calculate balances
• Calculate branch progress
• Open transactions
• Generate financial IDs
• Enforce repository-level business rules
• Read secure storage directly

Screen-state rule

A screen receives one immutable state object containing exactly what it needs.

Example:

final class HomeState {
  const HomeState({
    required this.netWorthByCurrency,
    required this.containers,
    required this.currentPlanSummary,
    required this.balancesHidden,
  });

  final Map<String, Money> netWorthByCurrency;
  final List<ContainerSummaryViewData> containers;
  final PlanSummaryViewData? currentPlanSummary;
  final bool balancesHidden;
}

View-data classes may be presentation-specific, but they must contain Money, integer percentages or preformatted non-financial labels. They must not contain floating-point money.

6.2 Application Layer

The application layer contains Riverpod controllers and platform-facing services.

Controllers are responsible for:

• Holding form or screen state
• Calling repositories
• Mapping typed failures to UI states
• Coordinating navigation results
• Preventing duplicate submissions
• Passing the current time through AppClock
• Asking notification services to schedule or cancel alerts after successful writes

Controllers must not:

• Contain SQL
• Duplicate repository business rules
• Directly edit cached balances
• Perform financial arithmetic using primitive numbers
• Depend on widget BuildContext
• Show snackbars or dialogs directly

Controller pattern

Use AutoDisposeAsyncNotifier for screens that load data and perform commands. Use simple providers for lightweight, synchronous derived state.

Do not use a global controller for the whole application. Each screen or workflow owns its state.

Examples:

• homeControllerProvider
• entryFormControllerProvider
• transferFormControllerProvider
• rebalanceControllerProvider
• planControllerProvider
• activityControllerProvider

Controller action example

Future<Result<void>> savePurchase() async {
  if (state.valueOrNull?.isSubmitting ?? false) {
    return const FailureResult(DuplicateSubmissionFailure());
  }

  // Build a typed command, call the repository and expose the result.
}

The real implementation must not include financial calculations inside the controller.

6.3 Domain Layer

The domain layer holds the rules that define correct financial behaviour.

It contains:

• Entities
• Enums
• Value objects
• Commands
• Repository contracts
• Policies
• Pure calculation engines
• Typed failures

The domain layer must compile and run in a pure Dart test environment.

Domain entities

Domain entities represent meaningful application concepts but are not Drift records.

Examples:

• MoneyContainer
• LedgerEntry
• Branch
• MonthlyPlan
• Reconciliation

Entities should be immutable. Changes are represented by commands or copied values rather than mutable public fields.

Value objects

Money

Money wraps signed integer piastres.

It supports:

• Addition
• Subtraction
• Negation
• Comparison
• Zero checks
• Safe allocation
• Parsing from user input
• Formatting through a dedicated formatter

It does not support construction from double.

BasisPoints

BasisPoints wraps an integer value.

Examples:

• 2500 = 25.00%
• 8000 = 80.00%
• 10000 = 100.00%

Percentage allocation uses integer arithmetic:

allocated piastres = total piastres × basis points ÷ 10,000

The division rounds down.

Commands

Commands carry validated intent into repositories.

Examples:

CreateContainerCommand
RecordPurchaseCommand
RecordIncomeCommand
CreateTransferCommand
ReconcileContainerCommand
CreateMonthlyPlanCommand
AddPlanIncomeCommand
UpdateBranchRuleCommand

Commands must not carry formatted strings for money. The presentation layer parses user input into Money before constructing the command.

Policies

Use focused policy classes or pure functions for rules shared by more than one repository.

Examples:

• Can this container become negative?
• Can this plan be activated?
• Does this transfer have sufficient funds?
• Does this entry count toward branch usage?

Do not create a policy class for a rule used once when a private repository function is clearer.

6.4 Data Layer

The data layer owns persistence.

It contains:

• Drift table declarations
• DAOs
• Database migrations
• Record-to-domain mappers
• Repository implementations
• Backup serialisation

DAO responsibility

A DAO may:

• Run SQL queries
• Return Drift streams
• Insert or update records
• Apply pagination
• Calculate sums in SQL
• Join related tables
• Execute private query helpers within a repository transaction

A DAO must not:

• Format money for display
• Show UI messages
• Decide notification copy
• Depend on Riverpod
• Make network calls

Repository responsibility

A repository implementation may:

• Enforce financial invariants
• Combine multiple DAOs
• Start transactions
• Return domain entities or projections
• Recompute derived cache fields
• Convert storage exceptions into typed failures
• Trigger pure domain calculations

Repositories must not:

• Depend on widgets
• Display messages
• Navigate
• Request biometric authentication
• Store user-facing formatted money strings

7. Repository Contracts

The following repository contracts form the primary boundary between application and data.

7.1 ContainerRepository

Responsibilities:

• Watch active container summaries
• Watch one container
• Watch net worth grouped by currency
• Create container and opening entry atomically
• Edit container metadata
• Change opening amount safely
• Reorder containers
• Archive and restore containers
• Determine whether a container can accept activity

Important rule:

Creating a container and its opening entry is one transaction.

7.2 EntryRepository

Responsibilities:

• Record purchase
• Record ordinary income
• Edit eligible entries
• Soft-delete entries
• Restore soft-deleted entries during undo
• Watch container entries
• Watch combined activity
• Query branch usage
• Produce paged results
• Recompute the affected container cache in the same transaction

Important rule:

Generic entry operations must reject independent modification of linked transfer entries.

7.3 TransferRepository

Responsibilities:

• Validate source and destination
• Validate available funds including fee
• Create transfer-out, transfer-in and optional fee entries atomically
• Edit every linked transfer entry atomically
• Soft-delete every linked transfer entry atomically
• Restore a deleted transfer atomically

Important rule:

A transfer is one domain operation even though it creates multiple ledger rows.

7.4 ReconciliationRepository

Responsibilities:

• Read the authoritative current balance
• Calculate the exact difference
• Save the reconciliation
• Save the adjustment or forgotten purchase when needed
• Update the container’s last-reconciled timestamp
• Watch reconciliation history

Important rule:

The repository must calculate the difference again inside the transaction. It must not trust a difference calculated earlier by the UI because the balance may have changed before Save was tapped.

7.5 BranchRepository

Responsibilities:

• Create and update reusable branch definitions
• Archive and restore branches
• Reorder branches
• Validate branch kind and limit mode
• Maintain category-to-branch defaults
• Watch branch definitions

Important rule:

Archiving a branch cannot remove it from historical plan snapshots.

7.6 PlanRepository

Responsibilities:

• Resolve the period for a selected date
• Create a monthly plan
• Add or remove plan income
• Link real income entries to plan income
• Copy branch definitions into plan snapshots
• Run the distribution engine
• Persist computed limits atomically
• Watch plan overview and branch progress
• Activate and close plans
• Apply month-end carry rules
• Preserve historical snapshots

Important rule:

Adding plan income and its real container income entry is one transaction.

7.7 SettingsRepository

Responsibilities:

• Watch settings
• Update currency and display preferences
• Update plan start day
• Update rebalance reminder days
• Update privacy preferences that belong in SQLite

Secrets such as PIN verification data must not be stored in the settings table.

7.8 BackupRepository

Responsibilities:

• Export a versioned representation of all restorable records
• Validate backup structure and value ranges
• Reject unsupported future versions
• Import all records in one transaction
• Preserve relationships and IDs
• Verify ledger invariants before commit

Important rule:

A failed import must leave the current database unchanged.

8. Database Architecture

8.1 Source of truth

SQLite is the durable source of truth.

The application must not maintain a separate in-memory ledger that can diverge from SQLite.

Riverpod state may cache screen data temporarily, but closing and reopening the application must reconstruct every value from the database.

8.2 Drift database

Use one AppDatabase class containing all tables and DAOs.

Enable:

• Foreign-key enforcement
• Write-ahead logging when supported
• Migration hooks
• Development integrity checks
• Indexed financial queries

Database creation and migrations must run before the application displays financial data.

8.3 Record naming

Use explicit Drift data-class names to avoid collisions:

@DataClassName('ContainerRecord')
class Containers extends Table {
  // Defined exactly in docs/03-data-model.md.
}

Domain mapping occurs outside widgets:

ContainerRecord <-> MoneyContainer
EntryRecord <-> LedgerEntry
BranchRecord <-> Branch

8.4 Cached balance

containers.cached_balance exists only to make container lists fast.

On every relevant entry change:

1. Insert, update, soft-delete or restore the entry.
2. Query the authoritative active-entry sum for every affected container.
3. Write the result to cached_balance.
4. Commit all changes together.

The application must provide a development integrity function that compares:

containers.cached_balance

with:

SUM(entries.amount WHERE deleted_at IS NULL)

Any mismatch is a critical defect.

8.5 Derived branch totals

Do not store:

• Branch amount used
• Branch amount remaining
• Branch progress percentage
• Pace
• Safe-to-spend amount

Compute branch usage with indexed SQL aggregation. Apply pace and safe-to-spend rules through the pure branch_progress.dart engine.

8.6 Foreign keys

Foreign keys should prevent invalid references while preserving required history.

Deletion behaviour must be conservative:

• Financial-history parents should normally use restricted deletion.
• Optional descriptive links may become null only if the PRD allows it.
• Archive is preferred over deletion.
• Soft-deleted entries remain linked.

Exact constraints belong in docs/03-data-model.md.

8.7 Indexing

At minimum, create indexes supporting:

• Container log ordered by occurrence time
• Branch usage within a date range
• Transfer-group lookup
• Reconciliation history
• Plan lookup by period
• Combined activity filters
• Soft-delete filtering

Expected indexes include:

entries(container_id, occurred_at)
entries(branch_id, occurred_at)
entries(transfer_group_id)
entries(category_id, occurred_at)
entries(deleted_at, occurred_at)
reconciliations(container_id, created_at)
monthly_plans(period_start, period_end)
plan_branch_limits(plan_id, branch_id)

The exact index declarations must be recorded in docs/03-data-model.md.

8.8 Pagination

Container and combined activity logs must use database paging.

MVP approach:

• Page size: 50 entries
• Request the next page near the end of the visible list
• Keep filter and sort parameters in controller state
• Cancel or ignore stale requests when filters change

For a stable first implementation, offset pagination is acceptable up to the 5,000-entry performance target. If profiling shows slow deep pages, replace it with keyset pagination using occurrence time and ID.

Never load every entry merely to display or sum a log.

9. Transaction Boundaries

Every operation below must run in one Drift transaction.

Operation	Rows involved
Create container	Container + opening entry + cached balance
Change opening amount	Opening entry + cached balance
Save purchase or income	Entry + cached balance
Edit entry	Entry + old/new affected container caches
Soft-delete or restore entry	Entry + affected container cache
Create transfer	Transfer-out + transfer-in + optional fee + both caches
Edit transfer	All linked entries + all affected caches
Delete transfer	All linked entries + all affected caches
Rebalance with difference	Reconciliation + adjustment/purchase + cache + last-reconciled time
Rebalance with zero difference	Reconciliation + last-reconciled time
Add plan income	Income entry + plan-income link + plan total + recomputed limits + cache
Remove plan income	Link/update + income handling + plan total + recomputed limits + cache
Recalculate plan	All plan snapshot limits
Close plan	Status + carry values for next plan
Restore backup	Every imported table and invariant check

Concurrent-write protection

The Save button must become disabled while its controller is submitting.

This protects against accidental duplicate taps, but repository correctness cannot depend only on the UI. Unique constraints and transaction validation must also protect critical operations.

10. Money Architecture

10.1 Money representation

All amounts are signed integer piastres.

1 EGP       = 100 piastres
85 EGP      = 8,500 piastres
125.50 EGP  = 12,550 piastres
-50 EGP     = -5,000 piastres

The database stores integers. Domain logic uses Money.

10.2 Parsing

Input parsing must:

• Accept 125, 125.5 and 125.50
• Reject more than two decimal places unless explicitly rounded by a documented rule
• Reject scientific notation
• Reject non-finite and floating-point forms
• Handle locale decimal separators through a controlled parser
• Return a typed validation result
• Never parse through double

A valid parsing strategy is string-based:

1. Trim permitted spacing.
2. Normalise the recognised locale decimal separator.
3. Validate digits and one optional decimal separator.
4. Pad the fractional part to two digits.
5. Combine whole and fractional digits into an integer.
6. Apply the sign only when that form permits negative input.

Purchase forms accept positive user input and apply the ledger sign internally.

10.3 Percentage arithmetic

Basis-point allocation:

allocation = incomePiastres * basisPoints ~/ 10000

Money accepts the full signed 64-bit SQLite INTEGER range in piastres (−9223372036854775808 through 9223372036854775807). Forms parse unsigned amounts by default; explicitly signed forms can enable negative input. Invalid or out-of-range input returns ValidationFailure. Checked arithmetic uses exact intermediates and raises RangeError if the final result cannot be represented. User-facing operations must translate range violations into validation failures at their boundary. Basis-point allocation floors toward negative infinity and accepts rates above 100% for progress calculations; branch-specific limits belong to branch validation.

10.4 Formatting

Formatting is a presentation concern.

A formatter receives:

• Money
• Currency code
• Locale
• Privacy state

It returns display text such as:

1,250.50 EGP
-85.00 EGP
•••••• EGP

Domain engines must never compare or calculate formatted strings.

11. Date and Period Architecture

11.1 Stored timestamps

Audit and occurrence timestamps are stored in UTC.

User-entered dates and times are interpreted in the device’s local timezone before conversion to UTC.

MVP timezone assumption

The MVP is single-device and uses the device’s current local timezone for financial-day boundaries. Full travel-safe IANA timezone support is outside MVP scope because it requires additional timezone infrastructure.

This limitation must be tested and documented before public release. The stored UTC instant remains unchanged if the device clock or timezone later changes.

11.2 Clock abstraction

Business logic must not call DateTime.now() directly.

Use:

abstract interface class AppClock {
  DateTime nowUtc();
  DateTime nowLocal();
}

Implementations:

• SystemAppClock for production
• FixedAppClock for tests

Pure engines receive the relevant date explicitly rather than depending on AppClock.

11.3 Plan period calculation

PlanPeriodCalculator is a pure Dart service.

Inputs:

• Anchor local date
• Month start day, 1 through 28

Output:

• Period start date
• Period end date

Examples:

Start day 1, anchor 12 Dec 2026
-> 1 Dec 2026 through 31 Dec 2026

Start day 25, anchor 12 Dec 2026
-> 25 Nov 2026 through 24 Dec 2026

Start day 25, anchor 28 Dec 2026
-> 25 Dec 2026 through 24 Jan 2027

Existing plans store their period boundaries. Changing the setting affects only newly created plans.

11.4 Effective date versus audit date

Every financial entry distinguishes:

• occurred_at: when the money movement happened
• created_at: when the record was created in the application
• updated_at: when it was last modified

Plan membership and running balances use occurred_at, not created_at.

12. Distribution Engine

distribution_engine.dart is a pure Dart module.

It must not import:

• Flutter
• Drift
• Riverpod
• Platform services
• intl

Input

Total plan income
List of branch allocation rules
Existing single-branch income allocations when applicable

Each rule includes:

• Branch ID
• Limit mode
• Fixed piastres or basis points
• Stable sort order

Output

Computed limit for each branch
Total assigned amount
Unassigned amount
Overage amount
Validation failures
Rounding allocation details when relevant

Calculation order

1. Validate input and branch uniqueness.
2. Validate no more than one remainder branch.
3. Calculate fixed allocations.
4. Calculate percentage allocations from total income.
5. Sum fixed and percentage allocations.
6. If the sum exceeds income, return exact overage.
7. Calculate remaining income.
8. Assign remaining income to the remainder branch when present.
9. Without a remainder branch, return it as unassigned.
10. Verify that no piastre disappeared.

Engine invariant

For a valid plan with a remainder branch:

sum(computed limits) == total distributable income

For a valid plan without a remainder branch:

sum(computed limits) + unassigned == total distributable income

Persistence boundary

The engine calculates values. PlanRepository persists them.

The engine must not know about SQL transactions or Drift records.

13. Branch Progress Engine

branch_progress.dart is pure Dart.

Input

• Branch kind
• Effective limit
• Used or funded amount
• Period start
• Period end
• Current local date
• Alert threshold

Output

• Used or funded amount
• Remaining amount
• Progress in basis points
• Elapsed-period basis points
• Safe-to-spend amount
• Progress state
• Whether the branch is ahead of pace
• Amount ahead of or behind pace

Integer progress

Progress is represented using basis points, not double.

progressBp = usedPiastres * 10000 ~/ limitPiastres

Visual widgets convert basis points into drawing coordinates at the final rendering boundary. Flutter rendering APIs may require double, but financial values must first be calculated as integers.

Allowed:

progress basis points -> visual fraction used only for pixel width

Forbidden:

money -> double -> financial calculation

Zero-limit behaviour

If limit is zero:

• Usage zero means empty progress.
• Positive usage means overspent.
• Safe-to-spend is zero.
• Division by zero must never occur.

Safe-to-spend

The engine must document and test the day-count rule explicitly.

MVP rule:

• If today is inside the period, include today in the remaining-day count.
• If today is before the period, use every day in the period.
• If today is after the period, remaining days equal zero.
• If remaining money is zero or negative, safe-to-spend equals zero.
• Integer division rounds down to piastres.

14. Navigation Architecture

Use go_router with a StatefulShellRoute.indexedStack.

The indexed stack preserves each tab’s navigation state and scroll position.

Root route structure

/
  /home
    /container/:containerId
    /container/:containerId/rebalance
    /container/:containerId/reconciliations
    /containers/new
    /containers/:containerId/edit
    /containers/archived

  /plan
    /plan/setup
    /plan/income/new
    /plan/branch/new
    /plan/branch/:branchId
    /plan/branch/:branchId/edit

  /activity
    /activity/entry/:entryId

  /settings
    /settings/security
    /settings/categories
    /settings/backup

Modal flows available above the current shell:

/entry/purchase
/entry/income
/transfer

Navigation rules

• Exactly four persistent tabs: Home, Plan, Activity and Settings.
• The quick-add button appears on Home, Plan and Activity.
• Switching tabs preserves the current branch state.
• Tapping the active tab may return that branch to its root.
• Financial IDs are passed as route parameters.
• Complex editable objects are loaded by ID, not passed as mutable route extras.
• Deep links to missing or archived data show a safe not-found state.
• App-lock protection occurs before financial screens become visible.

Route guards

Required guards:

• Application lock
• Valid entity existence
• Active-container requirement for new activity
• Existing-plan requirement where applicable

Route guards must not contain financial business logic. They may redirect based on repository results.

15. State Management Architecture

15.1 Provider categories

Infrastructure providers

Long-lived providers for:

• Database
• Clock
• ID generator
• Repositories
• Security service
• Notification service

Stream providers

Used for focused, read-only live data:

• Active container summaries
• Settings
• Current plan summary
• Reconciliation history

AsyncNotifier controllers

Used for workflows and screens with actions:

• Container form
• Entry form
• Transfer form
• Rebalance
• Plan setup
• Branch form
• Backup and restore

Family providers

Use parameterised providers for entity-specific screens:

containerDetailControllerProvider(containerId)
branchDetailControllerProvider(branchId, planId)

15.2 State immutability

State classes must be immutable.

They should expose explicit status rather than several loosely related booleans.

Preferred:

initial
loading
ready
submitting
success
failure

Avoid impossible states such as:

isLoading = true
isSubmitting = true
hasError = true

unless the screen design genuinely supports them.

15.3 Form state

Unsaved form input belongs in the controller, not SQLite.

A repository is called only when the user saves or an explicitly documented draft feature requires persistence.

15.4 Provider invalidation

Prefer reactive Drift streams over manual invalidation.

Manual invalidation is acceptable for:

• One-time commands whose result is not streamed
• Backup status
• Security state
• Notification permission state

Do not invalidate the entire application after every entry save.

16. Query and Projection Architecture

Screens should request projections suited to their needs instead of full entity graphs.

Examples:

Home projection

Container ID
Name
Icon
Colour
Type
Currency
Cached balance
Last activity time
Last reconciliation time
Rebalance-due state

Activity projection

Entry ID
Kind
Title
Container name
Category name
Branch name
Occurred time
Signed amount
Transfer group ID

Plan branch projection

Branch identity and style
Kind
Effective limit
Used or funded amount
Remaining amount
Alert threshold
Period boundaries

The data layer performs joins and sums. The domain layer calculates financial states. The presentation layer receives view-ready structured values.

Do not fetch receipt fields, full notes or unrelated records for a compact list row.

17. Search and Filtering Architecture

Activity and container logs use query objects.

Example:

final class ActivityQuery {
  const ActivityQuery({
    required this.pageSize,
    this.cursor,
    this.searchText,
    this.containerIds = const {},
    this.branchIds = const {},
    this.categoryIds = const {},
    this.entryKinds = const {},
    this.startUtc,
    this.endUtc,
    this.direction,
  });

  final int pageSize;
  // Other typed fields.
}

Rules:

• User search input is treated as data, never interpolated into SQL.
• Drift variables must be used for all search values.
• Search input should be debounced in the controller.
• An empty query returns recent activity.
• Changing filters resets pagination.
• Sort order must be deterministic: occurred_at DESC, then id DESC.

18. Security Architecture

18.1 Application lock

Security is split between:

• AppLockService
• BiometricService
• Secure device storage
• Route guard

SQLite must not store PIN verification secrets.

The lock state controls access to financial screens after:

• Cold launch
• Configured background timeout
• Explicit Lock action

Privacy during lock

Before unlock:

• Do not build financial Home content behind a transparent lock screen.
• Do not expose balances in recent-app previews where platform controls allow protection.
• Do not include amounts in notifications when privacy mode is active.

18.2 Hide balances

Hide-balances is a presentation privacy feature, not encryption.

It must affect:

• Home total
• Container cards
• Container details
• Plan totals
• Activity amounts where required by the design
• Widgets that expose financial amounts

The underlying values remain available to domain logic.

18.3 Sensitive logs

Release builds must never log:

• Money amounts
• Container names
• Entry titles or notes
• Branch names
• Backup contents
• PIN or biometric results beyond a non-sensitive status

The debug logger may log operation names and record IDs only when necessary.

19. Backup and Restore Architecture

19.1 Backup format

Use versioned JSON.

Top-level structure:

{
  "format": "rasid-backup",
  "version": 1,
  "exportedAtUtc": "2026-12-05T21:14:00Z",
  "appSchemaVersion": 1,
  "data": {
    "containers": [],
    "entries": [],
    "reconciliations": [],
    "categories": [],
    "branches": [],
    "monthlyPlans": [],
    "planBranchLimits": [],
    "planIncomes": [],
    "categoryBranchMap": [],
    "settings": []
  }
}

The exact record fields come from docs/03-data-model.md.

19.2 Export process

1. Open a consistent database read transaction.
2. Read all required tables.
3. Serialise integers as JSON integers.
4. Serialise UTC timestamps in ISO 8601.
5. Include format and schema versions.
6. Write to a temporary file.
7. Close the file successfully.
8. Move or share the completed file.

A partially written file must not be presented as a successful backup.

19.3 Validation process

Before modifying the current database:

1. Parse the complete JSON.
2. Validate format and supported version.
3. Validate required collections and fields.
4. Validate IDs and references.
5. Validate enum values.
6. Validate integer money and basis-point fields.
7. Validate one opening entry per container.
8. Validate transfer pairing.
9. Recalculate container balances.
10. Validate plan invariants.

19.4 Import process

After validation:

1. Ask for explicit user confirmation.
2. Begin one database transaction.
3. Replace restorable records in foreign-key-safe order.
4. Recompute all cached balances from entries.
5. Recheck critical invariants.
6. Commit only if every step succeeds.
7. Roll back automatically on any failure.

The import flow must never partially merge data unless a future product requirement explicitly adds merge support.

19.5 Backup versioning

Backup format version and database schema version are separate.

• Database migrations upgrade the application’s local SQLite structure.
• Backup migrations convert supported older backup documents before import.

Never assume their version numbers will remain identical.

20. Notification Architecture

LocalNotificationService wraps flutter_local_notifications.

The domain and repository layers do not directly call platform notification APIs.

Notification-event persistence

Persist notification events or state needed to guarantee:

• One threshold alert per branch per plan
• One overspending alert per branch per plan
• No duplicate alert after application restart
• Correct cancellation if an entry edit moves progress below the threshold

The exact notification-event table belongs in docs/03-data-model.md.

Notification flow

Financial write succeeds
  -> controller/application coordinator reads updated progress
  -> determines whether a notification transition occurred
  -> records notification event
  -> schedules or displays local notification

Financial data must be committed even if notification scheduling fails. Notification failure is a non-financial follow-up, not a reason to roll back a valid purchase.

21. Error Architecture

Use a sealed failure hierarchy.

AppFailure
  ValidationFailure
  StorageFailure
  NotFoundFailure
  ConflictFailure
  SecurityFailure
  BackupFailure

FinancialFailure
  InsufficientFundsFailure
  DuplicateContainerNameFailure
  ArchivedContainerFailure
  InvalidTransferFailure
  TransferIntegrityFailure
  PlanOverAllocatedFailure
  MultipleRemainderBranchesFailure
  MissingOpeningEntryFailure
  LedgerIntegrityFailure

Failures carry structured data, not final English messages.

Example:

final class InsufficientFundsFailure extends FinancialFailure {
  const InsufficientFundsFailure({
    required this.available,
    required this.requiredAmount,
  });

  final Money available;
  final Money requiredAmount;
}

FailureMessageMapper converts failures into centralised user-facing strings.

This allows:

• Exact amounts in messages
• Future localisation
• Consistent errors across screens
• Domain tests without UI text

22. Performance Architecture

22.1 Performance budgets

Operation	Target
Cold start to interactive Home	Under 1.5 seconds on target Android device
Save purchase and update local UI	Under 100 ms after database operation
Open a container with recent entries	Under 300 ms
Filter 5,000-entry activity history	Under 300 ms for common indexed filters
Scroll long activity list	Stable 60 fps
Distribution-engine calculation	Under 10 ms for 100 branches
Release APK per ABI	Under 25 MB target

These are engineering targets, not guaranteed across every device.

22.2 Performance rules

• Aggregate money in SQL rather than loading all rows into Dart.
• Use paginated logs.
• Use ListView.builder or slivers.
• Avoid rebuilding the entire tab shell for one balance change.
• Watch focused queries rather than the entire database.
• Keep custom painters independent of high-frequency unrelated state.
• Repaint progress visuals only when their inputs change.
• Use const widgets where practical.
• Avoid synchronous file operations on the UI isolate.
• Profile before adding complex caches.

22.3 Startup sequence

Flutter binding
  -> open database
  -> run migrations
  -> initialise secure lock state
  -> build App
  -> show lock screen or shell
  -> stream Home data

Notifications and backup services should initialise lazily unless a pending startup action requires them.

23. Testing Architecture

Testing follows a pyramid weighted heavily toward financial logic.

23.1 Pure unit tests

Fast tests for:

• Money parsing and formatting inputs
• Money arithmetic
• Basis-point arithmetic
• Distribution engine
• Branch progress
• Plan-period calculation
• Balance policies
• Transfer validation
• Plan activation rules

These tests do not initialise Flutter or SQLite unless formatting specifically requires Flutter bindings.

23.2 Database tests

Use a temporary or in-memory Drift database.

Test:

• Table constraints
• Foreign keys
• Index existence where practical
• Migrations
• Ledger sums
• Cached-balance recomputation
• Soft deletion
• Backdated entries
• Transfer pairing
• Reconciliation transactions
• Plan queries
• Backup import rollback

Every repository transaction must have at least:

• One success test
• One failure test proving rollback

23.3 Controller tests

Test:

• Loading and ready states
• Typed failure mapping
• Duplicate-submit prevention
• Command construction
• Repository call sequencing
• No direct financial calculation

Repositories and platform services are replaced with fakes or mocks.

23.4 Widget tests

Test the critical workflows and states:

• Empty Home
• Populated Home
• Purchase amount input
• Insufficient-funds error
• Rebalance difference display
• Plan over-allocation display
• Hidden balances
• RTL layout smoke test
• Large text-scale smoke test

23.5 Integration tests

At minimum:

1. Create container.
2. Record income.
3. Record purchase.
4. Transfer between containers.
5. Rebalance a container.
6. Create monthly plan.
7. Add salary.
8. Verify branch progress.
9. Export backup.
10. Restore and verify equal balances.

23.6 Golden financial scenarios

The test fixtures must include:

• The 20,000 EGP distribution example
• A transfer with a fee
• A negative rebalance
• A zero-difference rebalance
• A backdated purchase crossing running balances
• A period beginning on day 25
• A branch crossing 80% and then 100%
• A refund causing negative net branch usage
• Import failure with no existing-data change

24. Migration Architecture

24.1 Migration rules

Every schema change requires:

1. Update docs/03-data-model.md.
2. Increment the Drift schema version.
3. Add an explicit migration.
4. Add or update a migration test.
5. Verify existing financial rows remain unchanged.
6. Update the backup format only if exported structure changes.

24.2 Prohibited migration behaviour

Do not:

• Drop a financial table to simplify migration
• Recreate a user-data table without copying and validating its records
• Reset the database automatically after a migration error
• Change money units
• Convert integers through floating-point values
• silently discard unsupported enum values

24.3 Migration test fixtures

Keep representative old databases under test fixtures when migrations begin.

Each migration test should:

1. Create the previous schema.
2. Insert representative records.
3. Run the migration.
4. Assert relationships and balances remain correct.
5. Run Drift schema validation.

25. Build Configuration

25.1 Environments

The MVP requires two build modes, not separate backend environments:

Mode	Purpose
Debug	Development, assertions and safe diagnostic logging
Release	Daily use, no sensitive logs, production performance

No staging server is required because the MVP has no backend.

25.2 App configuration

Centralise:

• Working application name
• Default currency
• Default plan start day
• Default rebalance reminder
• Database filename
• Backup format name
• Page size
• Privacy timeout defaults

Do not scatter configuration literals through features.

25.3 Generated files

Drift and Riverpod generated files:

• Must be created by build_runner
• Must not be edited manually
• Should be committed if the repository workflow chooses deterministic generated-code commits
• Must always match source annotations before a ticket is marked done

Choose one repository policy during ticket A1 and record it in docs/PROGRESS.md.

Recommended for a single developer using AI agents: commit generated files so each reviewed commit builds without requiring hidden local generation steps.

26. Dependency Rules

Allowed dependency direction:

features -> application -> domain
features -> shared presentation
data -> domain
application -> domain
application -> platform services
main/app -> all composition roots

Forbidden dependency direction:

domain -> Flutter
domain -> Drift
domain -> Riverpod
data -> features
DAO -> widgets
repository -> BuildContext
shared widget -> feature controller

Import discipline

• A feature may use shared widgets.
• A shared widget must not import a feature.
• One feature should not import another feature’s private presentation files.
• Shared domain concepts belong in domain.
• Shared application services belong in application/services.
• Circular feature dependencies are prohibited.

27. Architectural Decisions

ID	Decision	Reason	Trade-off
ADR-001	Flutter for the client	Android first with an iOS path from one codebase	Requires Dart expertise
ADR-002	Drift over untyped SQLite access	Typed queries, migrations and reactive streams	Adds generated code
ADR-003	SQLite is the only durable source of truth	Prevents state divergence	All writes must respect transaction rules
ADR-004	Ledger entries determine balances	Complete audit history and reliable rebalance	Queries are more involved than direct balance editing
ADR-005	Cache container balance only	Fast Home screen while retaining derived truth	Cache must be transactionally maintained
ADR-006	Integer piastres and basis points	Exact calculations	Parsing and allocation need custom code
ADR-007	Pure distribution and progress engines	Maximum testability	Requires mapping at boundaries
ADR-008	Riverpod controllers per workflow	Focused state and testability	More small files
ADR-009	Four-tab indexed shell	Fast navigation with preserved tab state	Slightly higher retained widget memory
ADR-010	Archive instead of destructive deletion	Protects financial history	Database grows over time
ADR-011	Versioned JSON backup	Portable and inspectable	Initial MVP export may not be encrypted
ADR-012	Device-local timezone in MVP	Avoids new timezone dependency	Travel across timezones has known limitations
ADR-013	Custom MVP progress visuals	Avoids chart dependency for simple visuals	Requires careful accessibility implementation
ADR-014	Domain entity named MoneyContainer	Avoids Flutter Container collision	Product and Dart names differ slightly
ADR-015	Reactive reads, repository-controlled writes	Immediate UI updates with protected invariants	Requires discipline around provider design

28. Known Architectural Constraints

1. The MVP is designed for one user on one device.
2. Cloud synchronisation is not included.
3. Device-local timezone behaviour is not fully travel-safe.
4. Backup encryption is not guaranteed in the first internal build.
5. Cached container balances require strict transaction discipline.
6. Large-scale analytics beyond 5,000 to 20,000 entries are not an MVP target.
7. Card statement cycles and interest calculations are not modelled.
8. The application uses one currency per container and does not convert totals.
9. Platform notification delivery timing is controlled partly by Android.
10. Biometric availability and behaviour differ by device.

These constraints must not be hidden. If daily use exposes one as a serious problem, update the PRD before expanding the architecture.

29. Architecture Review Checklist

Before completing any feature, verify:

Domain

• Money remains integer piastres.
• Percentage remains integer basis points.
• Financial rules are not duplicated in widgets.
• Time is passed into pure logic.
• Expected failures are typed.

Data

• Widgets do not import Drift.
• Multi-row writes use one transaction.
• Soft-deleted entries are excluded from active calculations.
• Cached balances are recomputed in the same transaction.
• Queries use appropriate indexes.
• Financial history is preserved.

Application

• Controller prevents duplicate submissions.
• Controller does not perform financial arithmetic.
• Repository result is represented clearly in state.
• Reactive streams update dependent screens.

Presentation

• Loading, empty, ready and error states exist.
• Layout is RTL-safe.
• State is not communicated by colour alone.
• Tap targets are at least 48 dp.
• Financial strings use central formatters.
• User-facing text is centralised.

Tests

• Success case passes.
• Expected failure case passes.
• Transaction rollback is proven where relevant.
• flutter analyze is clean.
• Complete test suite remains green.

30. Next Step

Define every table, field, constraint, index and relationship in docs/03-data-model.md.

That document must resolve the storage details required by this architecture, including:

1. Ledger-entry signing and soft deletion
2. Exactly one opening entry per container
3. Transfer grouping
4. Reconciliation relationships
5. Monthly-plan snapshots
6. Single-branch income allocation
7. Category-to-branch mappings
8. Notification deduplication state
9. Settings ownership
10. Cached-balance integrity
11. Backup order and foreign-key behaviour
12. Indexes needed for logs and branch aggregation
