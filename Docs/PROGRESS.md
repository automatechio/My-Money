# PROGRESS

## Current
Next ticket: A5 — Database.
Start with A5 in `Docs/05-build-plan.md`, the schema and migration rules in `Docs/03-data-model.md`, and the database sections of `Docs/02-architecture.md`. Implement and test the specified Drift schema, seed data, indexes and migrations.
A5 in progress: schema v1, 20 indexes, seeds, UTC millisecond converter, foreign keys, WAL, generated Drift records, and three ledger checks are implemented. File reopen and Android SQLite window functions verified. Remaining: active-plan integrity check requires the D1 distribution engine, and an application-owned persistent database path when wiring the first consumer. Do not mark A5 complete until the plan check is resolved.
Verified toolchain: Flutter 3.50.1 stable, Dart 3.14.0.
Android baseline verified from a separate checkout on 2026-12-06: debug x86_64 APK built with compile SDK 37 and core-library desugaring, installed and launched on the API 36 emulator. Minimum supported API remains 24.

## Done
- A4 Core components and gallery — 2026-12-06 — Shared components, theme goldens and interaction tests; release arm64 build checked for absence of the gallery route and labels.
- A3 Design tokens and themes — 2026-12-06 — Added three themes, offline fonts, theme controller, motion and contrast tests. 34 tests passed.
- A2 Core types — 2026-12-06 — Exact signed piastres, basis points, formatting, typed results and failures, clock and UUID contracts. Full suite: 29 tests; both core money files have 100% line coverage.
- A0 Doc sync — 2026-12-06 — Applied Doc fix #1 through #9 across docs/03-data-model.md, AGENTS.md, and docs/05-build-plan.md.
- A1 Project, dependencies and tooling — 2026-12-06 — Created Flutter project rasid (minSdk 24), AGENTS §5 packages, strict analysis_options.yaml, folder skeleton, app_constants.dart, .gitignore, and smoke test.

## Known issues
(none yet)

## Decisions log
- 2026-12-06 — Adjusted tertiary text colours for all three themes to pass 4.5:1 contrast on standard surfaces, as documented in the design system.
- Doc fix #1: docs/03-data-model.md §13 — added midnight_gold to theme_mode enum and changed default to dark (schema version remains 1 pre-release).
- Doc fix #2: docs/03-data-model.md §12.3 — added seed branch "Bills" (kind bills, mode fixed).
- Doc fix #3: docs/03-data-model.md §12.3 — set fixed seed branches limit_value to 0 instead of NULL and noted editor shows 0 as "Set amount".
- Doc fix #4: docs/03-data-model.md §5 & §11 — added rule to pre-generate entry/plan_income IDs and run PRAGMA defer_foreign_keys = ON in transaction.
- Doc fix #5: docs/03-data-model.md §19.1 — added PRAGMA defer_foreign_keys = ON rule for backup import and noted listed order is preferred, not guaranteed.
- Doc fix #6: AGENTS.md §15 — replaced hard-delete line with "No hard deletes of user financial data in the MVP."
- Doc fix #7: AGENTS.md §3.2 & §9 — replaced shorthand paths lib/core/money.dart and lib/core/strings.dart with lib/core/money/money.dart and lib/core/strings/app_strings.dart.
- Doc fix #8: docs/05-build-plan.md D1 — fixed 103.75% overage at 20,000 EGP income from 150000 piastres to 75000 piastres (750 EGP).
- Doc fix #9: AGENTS.md §16 & docs/05-build-plan.md D2 — updated Pace safe-per-day golden example to 20 remaining days including today (9000 piastres = 90.00 EGP/day) and preserved elapsed 3870 bp.
- Generated code policy: commit generated files (.g.dart) so every reviewed commit builds without hidden local codegen steps.
- Android minimum SDK: 24 (Android 7.0) — matches Flutter 3.50 default and required by flutter_secure_storage 11.2.0, local_auth_android 2.3.1, and flutter_local_notifications 23.0.4.
- SQLite window-function support: Android API 36 x86_64 emulator, bundled SQLite 3.54.1, `row_number() OVER (...)` returned 1 on 2026-12-06. Windows in-memory query also passed.

## Doc issues found
(none yet)
