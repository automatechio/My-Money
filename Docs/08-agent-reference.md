Rasīd agent reference — numbered project rules

Use the repository-root AGENTS.md to locate the sections needed for the active ticket.
If this file conflicts with another doc, this file wins, except for schema details, where docs/03-data-model.md wins.

1. Project Identity

Item	Value
App name	Rasīd (working name, may change; never hard-code it outside core/constants.dart)
Type	Offline-first personal money manager, single user, single device
Platform	Android first. iOS later from the same codebase
Default currency	EGP (Egyptian pound), shown as EGP
Languages	English in the MVP. Arabic (RTL) comes later, so build RTL-safe from day one
Owner	One developer who builds with an AI agent. You are that agent

What the app does (one paragraph)
Every real place where the user's money sits is a container (Wallet, Home Vault, Vodafone Cash, CIB Visa). Each container has a balance, its own log, fast purchase and income entry, transfers to other containers, and a rebalance tool that records the difference between the app and reality. Each month, a monthly Income Plan splits the salary into named branches (Savings, Food, Subscriptions, Fun) with limits set as a percentage, a fixed amount or "the remainder". The app tracks every purchase against those limits with progress bars, a pace marker and a daily "safe to spend" figure.

Product qualities, in priority order
1. Correct. The money numbers are never wrong. A wrong balance is a critical bug.
2. Fast. Logging a purchase takes 3 taps and an amount. Screens open instantly.
3. Private. All data stays on the device. No network calls in core features.
4. Professional. The UI is calm, precise and consistent, and it looks like a finished product.
5. Smart. The app gives helpful defaults and live feedback (auto-picked branch, budget hint, pace) without being noisy.

If two qualities conflict, the higher one wins. Example: never speed something up with a cached value that can drift from the truth.

2. Read Order (every task)

1. Repository-root AGENTS.md (compact entry point)
2. docs/PROGRESS.md: what is done, what is next, known issues
3. The current ticket in docs/05-build-plan.md
4. docs/03-data-model.md: whenever you touch data
5. docs/06-coding-standards.md: whenever you write code
6. docs/04-design-system.md: whenever you touch UI
7. docs/01-prd.md and docs/02-architecture.md: when you need the why or the structure

Don't read the whole codebase for every task. Read the files the ticket touches, plus their direct imports.

3. Non-Negotiable Principles

These are rules, not suggestions. Breaking one makes the ticket fail.

3.1 Ledger, never overwrite
• A container balance is never typed or set. It is always SUM(entries.amount) for that container, excluding soft-deleted rows.
• Every change in money is an entry, including the opening balance (kind opening) and every rebalance difference (kind adjustment).
• containers.cached_balance is a speed cache only. Recompute it inside the same database transaction as any entry insert, update or delete. Nothing else may write it.

3.2 Money is integers
• Store every amount as int piastres. 125.50 EGP = 12550.
• Store every percentage as int basis points. 25.00% = 2500. 100% = 10000.
• double, num and Decimal are forbidden for money anywhere: database, domain, state or UI.
• Use the Money type (lib/core/money/money.dart) for every amount: parsing, maths and formatting.
• Round down when dividing money. Never lose a piastre: leftover piastres go where the rules in docs/03-data-model.md say.

3.3 Derived, not stored
• Branch "used", "remaining", "pace" and "safe per day" are always calculated from entries at read time. Never add a column for them.
• plan_branch_limits.computed_limit is the only stored engine output. Recalculate it whenever plan income or branch rules change.

3.4 Atomic writes
• Any operation that writes more than one row runs inside a single transaction(). Examples: create container + opening entry, transfer (two sides + fee), rebalance (reconciliation + adjustment), plan recalculation.
• If any step fails, nothing is saved.

3.5 Offline-first and private
• No HTTP, analytics, crash-reporting SDK or remote config in the MVP.
• The app must work fully in airplane mode.
• Never log amounts, names or notes to the console in release builds.

3.6 Pure core logic
• lib/domain/engine/distribution_engine.dart and lib/domain/engine/branch_progress.dart are pure Dart. They must not import Flutter, Drift, Riverpod or DateTime.now(). Pass time in as a parameter.
• These files carry the most tests in the project.

4. Domain Glossary (use these words exactly in code)

Term	Code name	Meaning
Container	Container	A real place where money sits
Entry	Entry	One signed money movement in one container
Entry kinds	EntryKind	opening, purchase, income, transferOut, transferIn, fee, adjustment
Transfer	transfer_group_id	Two linked entries between the user's own containers
Rebalance	Reconciliation	Real amount vs app amount; the difference becomes an adjustment entry
Branch	Branch	A named budget slice of monthly income (the reusable template)
Branch kind	BranchKind	spend, save, bills, debt
Limit mode	LimitMode	percent, fixed, remainder
Monthly plan	MonthlyPlan	One period's income plus a snapshot of branch limits
Plan income	PlanIncome	Links a real income entry to a plan
Period	PlanPeriod	From month_start_day to the day before the next one
Unplanned	branch_id == null	Spending not tagged to any branch

Sign convention: a negative amount means money left the container. A positive amount means money came in. A purchase of 85 EGP is stored as -8500.

Containers vs branches: containers answer where the money is. Branches answer what it's for. They are independent. A transfer between containers never counts as spending in any Spend branch.

5. Tech Stack (fixed, do not substitute)

Concern	Package / tool	Notes
Framework	Flutter (latest stable), Dart with sound null safety
Database	drift + drift_dev + sqlite3_flutter_libs	Typed SQL, migrations, streams
State	flutter_riverpod (+ riverpod_annotation, riverpod_generator)	AsyncNotifier per screen
Navigation	go_router	StatefulShellRoute for 4 tabs
Formatting	intl	Number and date formatting
IDs	uuid	v4 text ids
Security	local_auth, flutter_secure_storage	App lock (Milestone F)
Notifications	flutter_local_notifications	Local alerts only (Milestone E)
Fonts	google_fonts (bundle the fonts as assets for offline use)	Display: Space Grotesk. Body: Inter
Charts	fl_chart	Phase 2 only. The MVP donut and bars are custom painters
Codegen	build_runner	Drift and Riverpod
Testing	flutter_test, mocktail
Lints	flutter_lints (strict settings in analysis_options.yaml)

Adding a dependency: don't add any package that isn't listed here. If you believe one is needed, stop and explain in 3 lines: why it's needed, what the alternative is, and how much it adds to the app size.

6. Architecture in One Picture

Screen (widget)
  -> Controller (Riverpod AsyncNotifier)      UI state only
    -> Repository                             business rules, transactions, Result<T>
      -> DAO (Drift)                          queries and streams only
        -> SQLite file on device

Pure domain (no Flutter, no Drift):
  distribution_engine.dart   income + rules -> limits / unassigned / overage
  branch_progress.dart       entries + period + today -> used / pace / safe-per-day / state

• Widgets never import Drift.
• Repositories return Result<T> (success or a typed Failure) for expected problems: below zero, duplicate name, plan overage. They don't throw for these.
• The UI updates live through Drift streams, so a new entry moves balances and bars without a manual refresh.
• Full folder structure: docs/02-architecture.md.

7. Navigation Contract

• 4 bottom tabs, never more: Home · Plan · Activity · Settings.
• One floating "+" button on Home, Plan and Activity. It opens a sheet with Purchase · Income · Transfer.
• Rebalance, branch editor, branch detail, container form and entry form are pushed routes, not tabs.
• Don't add a tab, drawer or second floating button without a ticket that asks for it.

8. Performance Budgets

Metric	Budget
Cold start to interactive Home (mid-range Android)	under 1.5 s
Save a purchase (tap Save to UI updated)	under 100 ms
Scrolling a 5,000-entry log	steady 60 fps, using ListView.builder and paging
Balance and branch queries	use indexes; never load all entries into Dart to sum them
App size (release APK, arm64)	under 25 MB

Required indexes: entries(container_id, occurred_at), entries(branch_id, occurred_at) and entries(transfer_group_id).

9. UI Rules You Must Always Apply

• Use RTL-safe layout: EdgeInsetsDirectional, AlignmentDirectional and start/end, never left/right.
• Put all user-facing strings in one place (lib/core/strings/app_strings.dart for now, ready to move to ARB files for Arabic later). No inline literal strings in widgets.
• Numbers use tabular figures so digits line up.
• Tap targets are at least 48 dp.
• Every list has an empty state with one clear action.
• Every destructive action has either a confirmation or a 5-second undo.
• Support light and dark themes from the start, using theme tokens only. Never hard-code colours in widgets.
• The accent and state colours are listed in docs/04-design-system.md. Use them as defined.

10. How You Work (task protocol)

10.1 One ticket at a time
• Only do the ticket you're asked to do. Never start the next one.
• If you notice something outside the ticket that needs fixing, list it under "Follow-ups" in your report. Don't fix it.

10.2 Before you write code
Reply with a short plan (5 to 10 lines max): the files you'll create or change, the approach, and the test you'll write. Then go ahead, unless the plan changes the schema or deletes data. In that case, stop and wait for approval.

10.3 While you write code
• Write the ticket's test with the code, never "later".
• Keep diffs small and focused. Don't reformat files you didn't otherwise change.
• Run codegen when tables or providers change: dart run build_runner build --delete-conflicting-outputs.

10.4 Ambiguity
• If a detail is missing and a wrong guess cannot lose or corrupt data, choose the simplest option that fits the docs, state it as Assumption: … at the top of your report, and continue.
• If a wrong guess could lose or corrupt data (schema, migrations, deletes, balance logic), stop and ask one precise question.

10.5 When docs disagree
Follow this order of authority: docs/03-data-model.md (schema) > AGENTS.md > docs/06-coding-standards.md > docs/02-architecture.md > docs/04-design-system.md > docs/01-prd.md > the ticket text. Report the conflict under "Doc issues".

10.6 Schema changes
• Never change a table without first updating docs/03-data-model.md, then writing a Drift migration with a version bump and a migration test.
• Never use destructive migrations (drop or recreate) on tables that hold user data.

10.7 Bugs
Write a failing test that reproduces the bug first, then fix the code. Never change a correct test to make it pass.

11. Commands

flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter test test/domain            # pure engine tests only (fast)
flutter run
flutter build apk --release --split-per-abi

12. Definition of Done (every ticket)

A ticket is done only when all of these are true:
• flutter analyze shows zero issues.
• flutter test passes, including the new tests for this ticket.
• No double/num is used for money (check with a search).
• No balance, "used", "remaining" or progress value is stored as a writable field.
• Every multi-row write is inside a transaction.
• No inline user-facing strings and no hard-coded colours in widgets.
• Layout is RTL-safe (no left/right padding or alignment).
• docs/PROGRESS.md is updated.

13. Report Format (end of every task)

Reply in exactly this structure:

Ticket: <id> — <title>
Status: Done | Blocked (reason)
Assumptions: <none | list>
Files changed:
  + created/path.dart
  ~ modified/path.dart
How to run / see it: <steps>
Tests: <test file> — <N passed>
Definition of Done: all checked | <which item failed and why>
Follow-ups (not done): <list or none>
Doc issues: <list or none>

14. Progress Tracking

Keep docs/PROGRESS.md updated at the end of every ticket, in this format:

## Current
Next ticket: <id>

## Done
- <id> <title> — <date> — <one-line note>

## Known issues
- <issue> — <where> — <severity: low/med/high>

## Decisions log
- <date> — <decision> — <why>

Create the file in ticket A1 if it doesn't exist.

15. Forbidden (never do these)

• Using double, num or floating-point maths for money.
• Writing a balance or branch total directly.
• Network access in financial features, analytics, or sending user data off the device. The user-approved Android update check may read public GitHub release metadata only. Downloads require a user action.
• No hard deletes of user financial data in the MVP.
• Adding tabs, packages or tables that no ticket asks for.
• Weakening, skipping or deleting tests to get a green run.
• Leaving TODO as the only implementation of something a ticket requires.
• Using DateTime.now() inside the pure engine files.
• Using print for logging. Use a debug-only logger that is stripped from release builds.

16. Golden Examples (your logic must reproduce these exactly)

Distribution engine (income 20,000.00 EGP = 2,000,000 piastres)

Branch	Mode	Value	Limit (piastres)
Rent	fixed	500000	500000
Subscriptions	fixed	65000	65000
Savings	percent	2000 bp	400000
Food	percent	2500 bp	500000
Transport	percent	1000 bp	200000
Fun	remainder	—	335000
Sum			2000000

Rebalance: the app shows 124000 and the user counts 119000, so the difference is -5000. One adjustment entry of -5000 is created, and the new balance is 119000.

Transfer: Visa → Wallet, 2,000 EGP with a 10 EGP fee. Visa gets transfer_out -200000 and fee -1000. Wallet gets transfer_in +200000. Spend branches don't change.

Pace: on day 12 of a 31-day period, elapsed = 12/31 = 3870 bp (rounded down) ≈ 38.7%. If Food has a limit of 500000 and 320000 used (64%), it is ahead of pace. Safe per day (including today) = (500000 − 320000) / 20 days left = 9000 piastres = 90.00 EGP/day (rounded down).
