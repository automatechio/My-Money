05: Build Plan (Ordered Tickets)

Document Control

Item	Value
Product	Rasīd
Role	The ordered list of work. The agent does one ticket at a time, top to bottom
Total tickets	41 across 6 milestones (A to F)
Estimated effort	8 to 10 weeks part-time for one developer working with an AI agent
Progress tracking	docs/PROGRESS.md (updated at the end of every ticket)
Authority	Ticket scope is the lowest authority. If a ticket conflicts with docs/03-data-model.md or AGENTS.md, the higher document wins and the conflict is reported under "Doc issues"

1. How to Use This Plan

1. Find the first ticket in docs/PROGRESS.md under "Next ticket".
2. Do only that ticket. Never start the next one, even if it looks small.
3. Ship the ticket's tests with the code.
4. Finish with the report format from AGENTS.md section 13.
5. The human reviews the diff, runs the app, then asks for the next ticket.

1.1 Ticket size labels

Label	Meaning	Typical agent session
S	One focused change, under about 6 files	1 prompt
M	A feature slice with data, logic and UI	1 to 2 prompts
L	A large slice. If it grows past a day of review, split it and note the split in PROGRESS.md	2 to 3 prompts

1.2 Ticket fields

Every ticket below has: Goal, Depends on, Scope, Acceptance and Tests. "Out of scope" lines name tempting extras the agent must not do.

1.3 Gates

At the end of each milestone there is a Gate: a short checklist the human verifies on a real phone before starting the next milestone. A failed gate means fixing, not moving on.

1.4 Why this order

Decision	Reason
Money type and database before any screen	Every later screen depends on correct numbers
Design tokens and core components before feature screens	Every screen is then built from ready-made, theme-aware parts, so a design change applies everywhere
Containers and ledger before the Income Plan	The plan reads from entries, so entries must be correct first
Pure engines (D1, D2) before their UI	They carry the most risk and are the easiest to test
Security and backup before daily use, not after	Real money data should never live in an unprotected, unbackuped app

2. Milestone Overview

Milestone	Theme	Tickets	Result you can see
A. Foundation	Docs synced, project, money type, themes, components, database, shell	A0 to A7	Empty four-tab app in three themes, database ready, component gallery
B. Containers and ledger	Where money is	B1 to B9	Create containers, log purchases and income, see logs and balances, Activity tab
C. Transfers and rebalance	Matching reality	C1 to C4	Move money between containers, rebalance a container
D. Income Plan engine	What money is for	D1 to D7	Receive a salary and split it into branches with exact limits
E. Monitoring and visuals	Watching the plan	E1 to E7	Progress bars, donut, jar, alerts, month-end summary
F. Safety and release	Trust	F1 to F6	App lock, hide balances, backup and restore, final polish, release APK

3. Milestone A: Foundation

A0. Doc sync (documentation only, no code)

Size: S. Depends on: nothing.

Goal: remove contradictions between the docs before any code depends on them.

Scope (edit these files, then log each change in docs/PROGRESS.md under "Decisions log"):

1. Theme setting. docs/03-data-model.md section 13 says theme_mode is system | light | dark, but docs/04-design-system.md adds a third theme. Change the enum to system | light | dark | midnight_gold and the default to dark. This is a pre-release edit, so schema version stays 1.
2. Missing seed branch. The seed category map sends "Bills & Utilities" to a branch called "Bills", but the seed branch list has no "Bills" branch. Add a seed branch "Bills" (kind bills, mode fixed).
3. Fixed seed branches with NULL value. The engine cannot compute a fixed branch with a NULL value. Seed every fixed branch with limit_value = 0 and show it as "Set amount" in the editor.
4. Circular foreign keys. entries.plan_income_id points to plan_incomes, and plan_incomes.entry_id points back to entries. Add a rule: the repository generates both IDs first, then runs PRAGMA defer_foreign_keys = ON inside the transaction, so both rows can be inserted in either order.
5. Backup restore order. Section 19.1 of the data model inserts entries before reconciliations and plan_incomes, but entries reference both. Add the same defer_foreign_keys rule for the import transaction and note that the listed order is the preferred order, not a guarantee.
6. Permanent delete. AGENTS.md section 15 allows hard delete in an archive flow, but the PRD postpones permanent deletion. Change AGENTS.md to: "No hard deletes of user financial data in the MVP."

Acceptance: the six edits are made, nothing else changes, and PROGRESS.md lists them.

Tests: none (documentation).

Out of scope: any code, any new feature.

A1. Project, dependencies and tooling

Size: S. Depends on: A0.

Goal: a clean Flutter project that builds, analyses and runs.

Scope:
• Create the Flutter project (package name rasid, org chosen by the user).
• Add only the packages listed in AGENTS.md section 5, with Android minimum SDK noted in PROGRESS.md.
• Configure analysis_options.yaml with flutter_lints plus strict rules: strict-casts, strict-inference, strict-raw-types, and a lint banning print.
• Create the folder skeleton from docs/02-architecture.md section 5 (empty folders with a .gitkeep).
• Create docs/PROGRESS.md from the template in section 9 of this file.
• Create lib/core/constants/app_constants.dart holding the working app name, default currency, default plan start day, default reminder days, page size and database file name.
• Decide the generated-code policy (recommended: commit generated files) and record it in PROGRESS.md.

Acceptance:
• flutter pub get, dart run build_runner build --delete-conflicting-outputs, flutter analyze and flutter test all succeed.
• The app launches to a blank screen on an Android device or emulator.

Tests: one placeholder smoke test that pumps the app.

Out of scope: any real screen, database or theme.

A2. Core types: Money, BasisPoints, Result, Failures, Clock, IDs

Size: M. Depends on: A1.

Goal: the pure Dart building blocks every later ticket uses.

Scope:
• Money (signed integer piastres): add, subtract, negate, compare, isZero, isNegative, abs. No constructor from double.
• Money.parse(String): string-based parsing as described in docs/02-architecture.md section 10.2. Returns a typed result (value or ValidationFailure).
• BasisPoints with a safe applyTo(Money) that rounds down.
• Result<T> (success or failure) and the sealed AppFailure hierarchy from docs/02-architecture.md section 21, including InsufficientFundsFailure carrying available and requiredAmount.
• AppClock with SystemAppClock and FixedAppClock.
• IdGenerator (UUID v4) with a fake for tests.
• MoneyFormatter (the one place that turns Money into text such as 1,250.50 EGP), with an obscured option that returns •••••• EGP.
• lib/core/strings/app_strings.dart with the first strings.

Acceptance:
• Money.parse returns 12550 for "125.5", "125.50" and "125,50" (comma as decimal in the controlled locale rule); rejects "1e5", "12.345", "abc" and "" with typed failures.
• MoneyFormatter returns 125.50 EGP for 12550 and -85.00 EGP for -8500.
• A search of lib/ for double near money code returns nothing.

Tests: parsing table tests, arithmetic tests, basis-point rounding (2500 bp of 2000000 gives 500000; 3333 bp of 100 gives 33), formatter tests.

Out of scope: currency conversion, multi-currency.

A3. Design tokens and the three themes

Size: L. Depends on: A2.

Goal: the token system from docs/04-design-system.md sections 2 to 6 and 10, so every later widget reads tokens only.

Scope:
• Tier 1 primitives: colours, dimensions, durations, typography.
• Tier 2 semantics: the AppColorScheme contract and its three implementations (Dark, Light, Midnight Gold), plus spacing, radii, elevation and motion tokens.
• AppTextStyles (full type scale, tabular figures on numeric styles).
• AppTokens as a ThemeExtension with copyWith and lerp.
• AppTheme that builds ThemeData for each theme and also fills Material's own ColorScheme, TextTheme, button and input themes from the same tokens.
• MotionConfig helper that every animation will go through, honouring the OS reduced-motion setting.
• Bundle Space Grotesk and Inter as local font assets.
• A small ThemeController (Riverpod) that holds the chosen theme in memory for now. Persistence arrives in A7.

Acceptance:
• Switching theme at runtime cross-fades the whole app.
• A contrast test checks every text-on-surface pair against WCAG AA in all three themes.
• A search of lib/ outside core/theme/ finds no Color(0x, no numeric EdgeInsets literals and no Duration(milliseconds: literals.

Tests: contrast test (all themes), AppTokens.lerp test, a test that each theme implements every colour in the contract.

Out of scope: any component. Any screen.

A4. Core component library and the gallery screen

Size: L (split into A4a and A4b if review gets heavy). Depends on: A3.

Goal: build the shared components once, so every screen composes them.

Scope A4a (building blocks): AppButton (all variants, sizes and states), AppIconButton, AppCard, MoneyText, AnimatedMoneyText, AppTextField, SectionHeader, StatePill, SegmentedToggle, AppSnackbar, AppSheet, AppDialog.

Scope A4b (state and feedback): EmptyState, ErrorState, LoadingSkeleton (card, row and donut shapes), FilterChips, AppScaffold (large collapsing title, standard slots), shared press-feedback behaviour used by buttons and cards.

Gallery: a debug-only route /_gallery that renders every component in every state and a theme switcher at the top. It must be excluded from release builds.

Acceptance:
• Every component reads tokens only and honours reduced motion.
• Changing one token (for example radiusMd) visibly changes every component in the gallery with no other edit. The agent demonstrates this once in its report.
• Each component has a doc comment listing purpose, props and states.

Tests: widget tests for states (pressed, disabled, loading, error); golden tests for each visual component in all three themes; semantics-label tests on icon-only buttons.

Out of scope: AmountKeypad, IconColorPicker, progress bar, donut, jar, chips. They arrive with their features.

A5. Database

Size: L. Depends on: A2.

Goal: the complete Drift database exactly as written in docs/03-data-model.md.

Scope:
• Every table, column, type, default and enum with the Drift data-class names from docs/02-architecture.md section 8.3.
• The partial indexes from the data model (Drift needs these as custom statements in the migration; the agent adds them there).
• Migration v1 with PRAGMA foreign_keys = ON and PRAGMA journal_mode = WAL in beforeOpen.
• Seed data in onCreate only: the settings row, categories, branches and the category map.
• The development-only integrity checks from data model section 17, run in debug builds.
• Confirm the bundled SQLite version supports window functions; note the result in PROGRESS.md.
• Test helper that opens an in-memory database.

Acceptance:
• A fresh database has all 11 tables, all indexes and the seed data.
• All integrity checks return zero rows on a fresh database.

Tests: table existence, index existence, seed counts, a foreign-key violation attempt fails, integrity checks pass.

Out of scope: DAOs and repositories (they arrive per feature).

A6. App shell and navigation

Size: M. Depends on: A3, A4.

Goal: the four-tab app, with the quick-add button, ready for features.

Scope:
• go_router with StatefulShellRoute.indexedStack and the route map from docs/02-architecture.md section 14.
• AppTabBar (Home, Plan, Activity, Settings) with the sliding indicator and filled-icon animation.
• The global FAB (hidden on Settings) and QuickActionSheet (Purchase, Income, Transfer rows that navigate to placeholder routes).
• Four placeholder tab screens built with AppScaffold and EmptyState.
• Tapping the active tab scrolls to top, then returns to the tab root.
• A Settings placeholder with a theme selector (three live swatches) wired to ThemeController.

Acceptance:
• Tab state is preserved when switching tabs.
• The FAB opens the sheet with the specified motion.
• Theme switching works from Settings.

Tests: widget tests for tab switching, FAB visibility per tab, quick-action sheet routes.

A7. Settings repository and theme persistence

Size: S. Depends on: A5, A6.

Goal: the first real repository, to establish the pattern every later ticket follows.

Scope:
• SettingsDao, SettingsRepository (watch and update), Riverpod providers.
• Persist theme_mode; default is Dark on first launch.
• Wire ThemeController to the stored value.

Acceptance: the chosen theme survives an app restart.

Tests: repository watch/update tests, a controller test.

Gate A (verify on a phone):
• App opens in Dark, with four tabs and a working FAB sheet.
• Theme switch (Dark, Light, Midnight Gold) cross-fades and persists after restart.
• Gallery shows every component in all themes.
• flutter analyze clean, all tests green, no double used for money.

4. Milestone B: Containers and Ledger

B1. Container repository

Size: M. Depends on: A5.

Scope: ContainersDao and ContainerRepository: create (container plus its opening entry in one transaction), edit metadata, change opening amount, reorder, archive (blocked while it holds a balance unless the caller passes an explicit decision), restore, watch active list, watch one, net worth per currency. Case-insensitive unique active name.

Acceptance: creating a container with 1,000 EGP yields one opening entry of 100000 and cached_balance 100000; a duplicate active name returns DuplicateContainerNameFailure.

Tests: success and rollback for create; archive and restore; unique name; net worth excludes include_in_total = false and archived containers.

B2. Entry repository and balance engine

Size: L. Depends on: B1.

Scope: EntriesDao and EntryRepository: record purchase and income (sign applied here), edit, soft-delete, restore. Every write recomputes cached_balance in the same transaction. Block below-zero when allow_negative is false, returning InsufficientFundsFailure with exact numbers. Block writes to archived containers. Reject independent edits of linked transfer entries. Implement RunningBalanceCalculator (pure) and the paged container-log query (page size 50, sort occurred_at DESC, id DESC).

Acceptance: opening plus 50 random entries equals the expected sum; a backdated entry changes later running balances; soft-delete and restore round-trip.

Tests: property-style test with randomised entries; rollback proof on a forced failure; the integrity check passes after every test.

B3. Icon registry and IconColorPicker

Size: S. Depends on: A4.

Scope: the curated icon registry (about 40 icons mapped by string key, bundled locally), the shared IconColorPicker with a live preview chip. The registry is the only icon source for containers and branches.

Acceptance: an unknown icon key falls back to a safe default icon instead of crashing.

Tests: registry lookup, fallback, picker widget test, golden in all themes.

B4. Container form (create and edit)

Size: M. Depends on: B1, B3.

Scope: the container form screen (name, icon and colour, type, opening amount, description, allow negative, include in total) built from shared components. Show the warning when editing the opening amount ("This changes all balances after this date"). Controller with duplicate-submit protection and typed-failure messages.

Acceptance: creating and editing work end to end; errors show exact messages.

Tests: controller tests with a fake repository; widget test for validation messages.

B5. Home tab

Size: M. Depends on: B1, B4.

Scope: net-worth header (AnimatedMoneyText), per-currency totals, ContainerCard list with drag-to-reorder, archived link, empty state with "Create your first container". Live through Drift streams. The "this month" card shows a placeholder until the plan exists.

Acceptance: adding a container moves the total with the digit-roll animation; reorder persists.

Tests: widget tests for empty and populated states; stream update test.

B6. AmountKeypad and the entry form

Size: L. Depends on: B2, A4.

Scope: AmountKeypad (large keys, press nudge, long-press clears, emits validated Money). Entry form as an AppSheet: amount first, container picker, title, category, branch (placeholder until Milestone D), date and time, note, SegmentedToggle for Purchase or Income, "Save" and "Save and add another". Save success morph on the button.

Acceptance: 85 EGP saves as -8500; the keypad opens first; an insufficient-funds attempt shakes the field and shows "Wallet only has 120.00 EGP".

Tests: keypad input tests (no double decimals, two decimal places maximum); controller tests; golden for the keypad.

B7. Container detail and log

Size: L. Depends on: B2, B5, B6.

Scope: BalanceHeader, action row (Purchase, Income, Transfer, Rebalance buttons, the last two wired later), day-grouped paged log with daily totals and running balance, filters (kind, category, date range), text search (debounced), entry detail view, edit, delete with 5-second undo snackbar.

Acceptance: scrolling a 5,000-entry container stays smooth; undo restores balance.

Tests: paging test, filter test, undo test, performance smoke test with 5,000 seeded entries.

B8. Activity tab

Size: M. Depends on: B7.

Scope: combined log across containers with search, FilterChips (kind, container, category, date, direction), sticky day headers, and transfer rows displayed as movements, not purchases. Query object from docs/02-architecture.md section 17.

Acceptance: all filters combine; changing a filter resets paging.

Tests: query-building tests including a search string with quotes (must not break); paging.

B9. Archived containers screen

Size: S. Depends on: B1.

Scope: list archived containers, open their read-only log, restore. When archiving a container with a balance, show the choice from the PRD: transfer the balance elsewhere (wired fully in C2), archive anyway, or cancel.

Gate B:
• Create four real containers with real amounts.
• Log 20 purchases in under a minute total, with the keypad opening first.
• Every container's log explains its balance; undo works.
• Integrity checks pass after your testing session (debug build prints nothing).

5. Milestone C: Transfers and Rebalance

C1. Transfer repository

Size: M. Depends on: B2.

Scope: TransferRepository: create (transfer_out, transfer_in, optional fee, one shared transfer_group_id), edit all sides, soft-delete and restore all sides. Validate source differs from destination, both active, amount above zero, funds sufficient including fee.

Acceptance: Visa to Wallet 2,000 with a 10 fee gives Visa -200000 and -1000, Wallet +200000; total across both changes by exactly the fee.

Tests: success; rollback when the second write fails; delete removes all sides; the transfer integrity check passes.

C2. Transfer form

Size: M. Depends on: C1.

Scope: from and to pickers with an animated swap button, amount (keypad), fee, date, note, optional savings tag. Also wires the "transfer remaining balance" option in the archive flow (B9).

Tests: swap behaviour, validation messages, controller tests.

C3. Reconciliation repository

Size: M. Depends on: B2.

Scope: ReconciliationRepository: recompute the difference inside the transaction (never trust the UI value), write the reconciliation and either an adjustment entry or a purchase (forgotten expense), update last_reconciled_at. Zero difference writes checked_ok and no entry. Watch history. Rebalance-due calculation (pure, uses AppClock and the setting).

Acceptance: app 124000, real 119000: one entry of -5000, new balance 119000; the stored expected value is the in-transaction balance even if an entry was added after the screen opened.

Tests: all reasons; zero difference; stale-UI test; rollback.

C4. Rebalance screen and history

Size: M. Depends on: C3, B7.

Scope: large app balance, real-amount keypad, animated difference figure, reason rows (forgotten purchase opens the entry form pre-filled), history list, due badge on ContainerCard and detail header.

Gate C:
• Transfer between two real containers; totals correct; Spend branches (none yet) unaffected.
• Rebalance each container once; difference recorded and balance equals the real amount.
• Delete a transfer; both sides vanish.

6. Milestone D: Income Plan Engine

D1. Distribution engine (pure)

Size: L. Depends on: A2.

Scope: distribution_engine.dart following docs/03-data-model.md section 15 exactly. Output: computed limits, assigned total, unassigned, overage, typed failures (over-allocation, multiple remainder branches, invalid input). No Flutter, Drift, Riverpod, intl or DateTime.now().

Acceptance (all must pass):
• 20,000 EGP example: 500000 / 65000 / 400000 / 500000 / 200000 / 335000, sum 2000000.
• 20,001.37 EGP: the sum of limits equals 2000137 exactly with a remainder branch.
• Branches totalling 103.75%: rejected with an overage of exactly 75000 piastres (750 EGP at 20,000 income). Show the arithmetic in the test comment.
• Two remainder branches: rejected.
• No remainder branch: unassigned equals income minus assigned.
• Zero income: all percentage limits are 0, no division by zero.

Tests: the list above plus randomised property tests (sum invariant).

Checkpoint: run the engine checkpoint prompt before moving on.

D2. Plan period calculator and branch progress (pure)

Size: L. Depends on: A2.

Scope:
• PlanPeriodCalculator with the examples from docs/02-architecture.md section 11.3 (start day 1, 25, and the December 28 case).
• branch_progress.dart: used, remaining, progress in basis points, elapsed-period basis points, state (empty, normal, attention, warning, over), ahead-of-pace amount, safe-to-spend. Day-count rules from docs/02-architecture.md section 13.

Acceptance: golden example from AGENTS.md section 16: limit 500000, used 320000, day 12 of 31; progress 6400 bp, elapsed 3870 bp, ahead of pace. Safe per day uses the documented rule and the test states which rule it asserts. Zero limit with usage is over; after period end safe-to-spend is zero.

Tests: table-driven, including boundary days and the 70, 80 and 100 percent thresholds.

Note for the agent: per the documented architecture rule (today included), day 12 of 31 leaves 20 days, so the golden value in AGENTS.md section 16 is 9000 piastres per day (90.00 EGP/day).

D3. Branch repository and category map

Size: M. Depends on: A5.

Scope: BranchRepository: create, edit, rename, archive, restore, reorder, watch; validate alert_at_bp range, name uniqueness among active branches, linked container rules; read and write category_branch_map with the archived-branch-as-no-suggestion rule.

Tests: CRUD, uniqueness, map behaviour with archived branch.

D4. Branch editor screen

Size: M. Depends on: D1, D3, B3.

Scope: name, icon and colour, kind, SegmentedToggle for % and EGP with live conversion at the current plan income, limit value, linked container, month-end rule, alert percentage, and a live preview of the computed limit calling the pure engine. Remainder mode hides the value field.

Acceptance: switching 25% to EGP at 20,000 income shows 5,000.00; switching back restores 25.00%.

Tests: controller tests with the fake engine input; conversion round-trip test (no drift beyond rounding rules, documented).

D5. Plan repository

Size: L. Depends on: D1, D2, D3, B2.

Scope: PlanRepository: resolve the period for a date from month_start_day; create a plan by copying active branches into plan_branch_limits (the snapshot); add plan income (creates the real income entry, the plan_incomes row, updates total_income, reruns the engine and rewrites computed_limit and effective_limit, all in one transaction using deferred foreign keys); remove plan income; edit a limit for one period; activate (block on over-allocation); template copy for a new period; enforce one active plan and non-overlapping periods; closed plans are read-only for limits.

Acceptance: adding a 3,000 bonus "by plan" grows only percentage and remainder limits; "single branch" grows only the target; deleting a plan income recalculates; changing a branch template does not change a closed plan.

Tests: each rule above, rollback on engine failure, snapshot independence.

D6. Plan setup and "I got paid" flow

Size: L. Depends on: D4, D5.

Scope: Plan tab empty state ("Create this month's plan"), setup screen listing branches with live computed limits, the Unassigned and Over chips with exact numbers and one-tap fixes, "I got paid" sheet (amount, container, label, date, distribution choice), "Start from template" prompt for a new period.

Acceptance: payday flow completes in about 30 seconds on the golden example and shows the six exact limits.

D7. Settings: plan options

Size: S. Depends on: D5.

Scope: month start day (1 to 28), rebalance reminder days, category-to-branch mapping screen. Changing the start day affects only new plans, with a message saying so.

Gate D:
• Enter your real salary and branches; the six-line golden example also matches by hand calculation.
• Over-allocate on purpose; the exact overage appears and Save is blocked.
• Add a bonus both ways and confirm the effect.

7. Milestone E: Monitoring and Visuals

E1. Branch usage queries and progress providers

Size: M. Depends on: D2, D5.

Scope: indexed SQL aggregation for Spend, Bills and Debt usage, the Save funding query, and the Unplanned total; streams that feed branch_progress.dart with the clock; period membership by local date.

Acceptance: a purchase dated on the 24th with start day 25 counts in the previous plan; a transfer between containers changes no Spend branch; a refund tagged to a branch reduces usage and may show net credit.

Tests: each rule above; query plan check that the branch index is used (documented in the report).

E2. Live budget hint in the entry form

Size: S. Depends on: E1, B6.

Scope: the branch field now lists active plan branches, auto-selects from the category map, and shows "Food: 1,800 left → 1,715 after this", recoloured amber past the alert threshold and red past 100%, with a text label as well as colour.

E3. ProgressBarWithPace and BudgetDonut

Size: L. Depends on: A4.

Scope: both as CustomPainter components with gated shouldRepaint, animated through MotionConfig, textual semantic summaries, RTL mirroring, overflow striped segment, slice tap callbacks. Added to the gallery.

Tests: golden tests at 0, 50, 85, 100 and 130 percent in all themes; semantics text; RTL golden.

E4. Plan tab

Size: L. Depends on: E1, E3, D6.

Scope: period selector, BudgetDonut overview with "Left this month", day and pace line, branch cards (ProgressBarWithPace, StatePill, remaining, safe-per-day, ahead-of-pace text), Unassigned, Over and Unplanned chips, add-income and add-branch actions. Home "this month" card finally wired to real data (B5 placeholder replaced).

E5. Branch detail and kind visuals

Size: L. Depends on: E3, E4.

Scope: branch detail screen; SavingsProgress jar (wave loop, static under reduced motion, check stamp at target); amount-based bills view (checklist items arrive in Phase 2, per the PRD); shrinking debt bar; tagged-entry list; six-month history mini bars.

E6. Local notifications

Size: M. Depends on: E1.

Scope: LocalNotificationService; alert at threshold and at 100 percent once per branch per plan using notification_events; rebalance reminder; payday reminder; period-ending and unassigned prompts; per-category toggles; privacy rule (no amounts on lock screen when privacy mode is on). A failed notification never rolls back a saved entry.

Tests: deduplication (edit an old entry; no second alert), restart persistence.

E7. Month-end summary and close

Size: L. Depends on: E4, D5.

Scope: month-end card (branches on budget, total saved, biggest overspend, comparison to last month), confirmation step that applies each branch's month-end rule into the next plan's carried_in (rollover, move to savings as a real transfer, or reset), closes the plan, and creates the next plan from the template.

Acceptance: 600 EGP left in Food with rollover adds +600 to next month's Food effective limit; closed plan limits become read-only.

Gate E (the real test): use the app for one full payday cycle with real data.
• Median time to log a purchase is under 10 seconds.
• Branch bars match a hand calculation at three random moments.
• Alerts fire once, not repeatedly.
• Month-end rollover is correct.

8. Milestone F: Safety and Release

F1. App lock

Size: M. Depends on: A6.

Scope: AppLockService with PIN stored hashed in secure storage, optional biometric unlock, timeout setting, route guard, lock screen that builds no financial content behind it, a PIN recovery explanation (no reset exists in the MVP; the user is warned during setup and told to keep a backup).

Tests: guard redirect tests; lock after background timeout.

F2. Hide balances

Size: S. Depends on: F1.

Scope: a single privacy flag read by MoneyText and AnimatedMoneyText, so every balance surface is covered by one change. Quick toggle on Home. Audit that charts, notification text and the Activity list also obey it.

F3. Backup export

Size: M. Depends on: A5.

Scope: versioned JSON from docs/02-architecture.md section 19 including soft-deleted entries and excluding notification_events; written to a temp file then shared; warning that the file is unencrypted and sensitive; backup reminder setting.

F4. Backup import and restore

Size: L. Depends on: F3.

Scope: full validation before any change (structure, enums, integers, references, one opening entry per container, transfer pairing, recomputed balances), confirmation step, single transaction with deferred foreign keys, recompute caches, integrity checks, automatic rollback on failure.

Acceptance: export, wipe, import gives identical balances, branch totals and plan limits; a damaged file changes nothing.

Tests: round-trip equality test over a large fixture; five corrupted-file variants each leave the database unchanged.

F5. Polish pass

Size: M. Depends on: all above.

Scope: every list has an empty, loading and error state; skeletons shaped like content; every micro-interaction from docs/04-design-system.md section 6.3 present and routed through MotionConfig; reduced-motion pass; 1.3 and 1.6 text-scale pass; RTL smoke pass with an Arabic container name; haptics where specified.

F6. Performance, accessibility audit and release build

Size: M. Depends on: F5.

Scope: profile cold start, 5,000-entry scrolling and save latency against the budgets in AGENTS.md section 8; fix any miss; screen-reader pass on core flows; run the full architecture checklist; build the release APK (--split-per-abi); confirm no sensitive logging and that airplane mode works end to end; tag the release.

Gate F (release to yourself):
• All budgets met or the miss is logged with a reason.
• Full restore drill passes on a second device or after a wipe.
• 30-day daily-use validation begins (targets in docs/01-prd.md section 16).

9. docs/PROGRESS.md Starter Template

Create this file in ticket A1 with exactly this content.

# PROGRESS

## Current
Next ticket: A0

## Done
(none yet)

## Known issues
(none yet)

## Decisions log
- Generated code policy: <fill in during A1>
- Android minimum SDK: <fill in during A1>
- SQLite window-function support: <fill in during A5>

## Doc issues found
(none yet)

10. Dependency Map

A0 -> A1 -> A2 -> A3 -> A4 -> A6 -> A7
              \-> A5 ------------/
A2 -> D1, D2 (pure, can be built any time after A2)

A5 -> B1 -> B2 -> B6 -> B7 -> B8
 B1 -> B4 -> B5      B3 -> B4, D4
B2 -> C1 -> C2       B2 -> C3 -> C4

D1, D2, D3 -> D5 -> D6 -> D7
D4 needs D1, D3, B3
D5 + D2 -> E1 -> E2, E6
A4 -> E3 -> E4 -> E5, E7
F1 -> F2      A5 -> F3 -> F4      all -> F5 -> F6

Parallel-safe tickets: D1 and D2 are pure Dart with no dependency on the database or UI, so they can be built earlier (for example right after A2) if you want to de-risk the engine first. This is optional; the default order above is fine.

11. Scope Control Rules

1. Freeze. Nothing outside this plan is built until Gate F passes and 30 days of real use are done.
2. Parking lot. New ideas go to a "Parking lot" list at the bottom of PROGRESS.md, not into the current ticket.
3. Split rule. If an L ticket produces a diff the human cannot review in about 30 minutes, the agent proposes a split and waits for approval.
4. Schema changes mid-build. Edit docs/03-data-model.md first, bump the schema version, write the migration and its test, then continue.
5. Failing gate. Fix first. Never begin the next milestone with a known balance, transfer or engine bug.
6. Phase 2 (after the validation period): reports, recurring entries with a subscription checklist, receipt photos, Google Drive backup, encrypted backups.

12. Next Step

The next file is docs/06-coding-standards.md, which turns the architecture into concrete rules for naming, file structure, state, testing, documentation and code comments, so any designer or programmer can read the code. After that comes prompts/build-prompts.md, the exact prompts you paste into the agent for each ticket, beginning with A0.