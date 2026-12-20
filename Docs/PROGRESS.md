# PROGRESS

## Current
Rasidy 1.1.2 ledger changes ready on development-1. See [decisions](feedback/19-ledger-1.1.2.md), [notes](feedback/20-release-1.1.2.md), test/data/repositories/entry_changes_test.dart and test/features/entry_changes_ui_test.dart. Optional reconciliation reason, explicit expense or linked deposit, protected historical checks, income corrections and atomic bulk classification. No schema change. Flutter analysis clean, 299 Flutter tests, six Python tests and Kotlin update checks passed. Release and push manual. Next ticket is Android acceptance on upgrade from 1.1.1. Compare old balances and closed reports, assign expenses, check both signs of reconciliation and move an income between periods without a second deposit.

Rasidy 1.1.1 Plan UI on development-1. See [the design](feedback/17-plan-ui.md), [release notes](feedback/18-release-1.1.1.md) and test/features/plan_layout_test.dart. Monthly summary, period menu, branch cards, activity and due items redesigned. No schema or engine changes. Analyzer clean, 293 Flutter tests, 6 Python tests and Kotlin update checks passed. Next ticket is Android acceptance after manual release and push. Upgrade from 1.1.0, compare the same month before and after, check Arabic at maximum system font, payment editing with keyboard, hidden amounts, closed periods and back navigation.

Rasidy 1.1.0 transition on development-1. See PROJECT_MAP.md. Legacy APK aliases now opt-in at publication. Keep the Rasid filename prefix on 1.1.0 for the exact download URLs expected by 1.0.9. For later Rasidy filenames, enable legacy aliases if devices might skip 1.1.0. Six Python tests, 16 focused Flutter tests and analysis passed. Signed preparation runs the complete suite again. Next ticket is device acceptance of upgrade from 1.0.9, Arabic launcher mask, unlock, double back, long schedule items and monthly summary. Publish and push remain manual.
Release Manager now uses the native Windows multiline RTL editor, counts Android notes length and previews saved release notes separately. See PROJECT_MAP.md and tools/tests/test_managers.py. Five Python tests (including native selection, focus and mocked prepare), 291 Flutter tests and analysis passed. Next check the notes preview against the phone update dialog on the next owner-prepared release. No publish or push.
Android checks the latest stable release update.json before the REST API. See PROJECT_MAP.md and tools/github_release.py. Publishing and resume verify its digest along with the APKs. Analyzer and 291 Flutter tests, Kotlin source selection and version checks, 4 Python tests and Android debug build passed. Temporary manifest matched all three published v1.0.8 APKs. Next verify the first public manifest and in-app check after the owner publishes. Old clients still use REST until upgraded. No release or remote push in this task.
[Templates, legacy schedules and device reset](feedback/16-templates-reset.md) implemented locally on development-1. Analyzer clean, 291 Flutter tests and Android debug build passed. The reset test mocks the platform call. Next verify Android reset on a disposable device with synthetic data, export an external backup first and check relaunch. Verify legacy schedule opt-in and template edits on device. No new release or push.
[Advisory plans](feedback/15-advisory-plan.md) implemented on development-1 for 1.0.7. Open v2 periods upgrade on open or restore. Closed snapshots stay unchanged. Underfunded income posts once and preserves fixed targets. Percentage and remainder targets recalculate from cumulative income. Spending can exceed targets within wallet rules. Analyzer clean, 288 Flutter tests and 4 Python tests passed. Next ticket is Android upgrade acceptance from 1.0.6 via Settings. Check old closed history, a 500 deposit against 2650, in-period replacement, an additional deposit, overspending and balance rejection on device. Keep branch push and main merge manual.
Translation Manager native RTL and English focus fixes retained.
[Payday and everyday Plan journey](feedback/14-plan-journey.md) implemented. Next is on-device acceptance of Arabic Plan creation, early deposit, positive reconciliation, extra income, purchase and closed-month history. Verify remembered screenshots and Android upgrade on device. Keep GitHub publishing and branch push manual.
E and F implemented. G local checks complete. Next is device acceptance and dark preview approval. Read [G evidence and remaining gates](feedback/12-phase-g.md) and [installation review](feedback/01-installation.md). Need the exact installation warning, phone model, OS and source. No release, signing, upload or push without owner instruction.
F5/F6 device acceptance and Gate E payday-cycle validation remain open.
Start with the Gate E and Gate F checks in Docs/05-build-plan.md. Local Android 1.0.6+8. Analysis clean, 283 Flutter tests and two offline manager tests passed. Verified signatures, hashes, ABI and increasing codes against 1.0.5 on all splits. On a disposable Android 36 x86_64 AVD, adb install -r preserved firstInstallTime and appId. Cold launch reached Home. No existing user data or browser/installer interaction tested. Local-only build includes owner label overrides from the working tree. No upload. Run on a physical phone with sample records before the real-use trial. Confirm PIN and biometric recovery behavior, notifications, backup restore on another device, accessibility and performance budgets. iOS is unverified.
Release keys are local to the developer account in ~/.rasid. Keep the signing files private and backed up. The older debug APK uses a different certificate.
Verified toolchain: Flutter 3.50.1 stable, Dart 3.14.0.
Android baseline verified from a separate checkout on 2026-12-06: debug x86_64 APK built with compile SDK 37 and core-library desugaring, installed and launched on the API 36 emulator. Minimum supported API remains 24.

## Phase G · 2026-12-17 · local checks
- Clean analyzer and 280 Flutter tests passed. Drift debug diagnostics report multiple AppDatabase instances during scratch restore tests. The independent in-memory executors do not share the ledger. Kotlin version checks and offline verification of six existing APKs passed. Android 16 emulator updated 1.0.3 to 1.0.4 offline. No E–G APK built. See feedback/12-phase-g.md for device-only gates.
- Fixed report references to exclude unrelated opening entries and capture the plan's actual income IDs. Funded next-draft previews show updated limits before confirmation. Historical settings and unposted drafts have separate retention policies.

## Phase F · settings and appearance
- Six settings destinations with immediate language and display mode controls, previews, privacy, permissions, budget links, backup and update controls. Enhanced dark contrast is optional pending owner review of [color comparisons](feedback/dark-review.html). Light palettes and navy unchanged.
- Clean analyzer, 276 tests passed including route navigation in both directions at 160% and contrast checks. Physical brightness and screen-reader review pending.

## Phase E · schema 4 · local only
- Archive by default, with immutable report and no wallet transfer. Funded carry, new-income obligations, user-selected percent of remainder and exact income scaling are distinct. When the adjacent draft does not exist, confirm a destination in its setup before activation. One incoming source per target branch. Arrears consume the carried amount oldest first. No automatic debt for uncovered amounts.
- 274 Flutter tests passed including eight settlement cases with seven wallets, rollback, old transfer rules and backup restore. Clean analyzer. Physical payday cycle pending.

## Phase D · schema 3 · local only
- New plans enforce EGP spending on active dates. Previously saved plans keep version 1 calculations. Spending and donor allocations are linked by entry ID. Authorization checks the preview again within the ledger transaction. Coverage uses free funds only. To release a scheduled commitment, explicitly reduce its target first.
- Savings retention uses the original funded goal. Scheduled items reserve unpaid amounts, support partial payments and optional local reminders. Copying resets payment history and one-period exceptions. Existing purchases can be linked by editing. Unposted purchases are separate secure device records outside the backup, rechecked when resumed.
- Schema 1 and 2 disk upgrade and backup compatibility, failed upgrade rollback, donor conservation, invalid and concurrent attempts, forced transaction failure, fee, edit, deletion, restore, recurrence and dialog checks in test/data/repositories/phase_{c,d}_test.dart. Phone notifications and physical device migration still require acceptance. Old binaries cannot open schema 3. Keep a pre-upgrade backup for rollback.
- Flutter analyzer clean and 266 tests passed. No release, tag or push.

## Phase C · schema 2 · local only
- Per-period identity, limit, alert, destination and closing rule. Copy any saved month into a new plan or review replacement of a draft. Existing drafts retain income links and protected limits. A previously altered historical name or icon absent from v1 can only be seeded from the surviving library record.
- Explicit branch selection and filters. Retain legacy categories and mapping data. Next-period income uses actual deposit dates with unique links. Future drafts display reserved income, with a check of opening EGP funds against early income and positive carry at activation. This does not enforce spending limits before phase D.
- Migration and compatibility tests use test/fixtures/legacy_v1.json, captured from the actual previous schema with synthetic data. SQLite on disk tested for upgrade, failed migration rollback, retry, old backup import, new backup round trip and corrupt data rejection. No phone database touched. Before device rollout, keep a verified v1 backup for rollback. Old binaries cannot open schema 2.
- Clean Flutter analyzer and 255 passing tests. No release, tag or push.

## Arabic typography and Phase B · local only
- Bundled Tajawal regular, medium and bold under OFL. Inter and Space Grotesk retain Latin letters and digits. Tested Arabic and Latin text metrics at 100% and 200%. Native phone checks still pending.
- Clean analysis and 248 tests passed. Legacy closed period restored into a fresh schema 1 database. Proposed cross-period calculations are worked examples under test only. No schema or production budget logic changes.

## Phase A · local changes since 1.0.4
- RTL monetary animation uses the entire string. Branch symbols and colours propagate through plan creation, saved rules, spending and review. Reused branch identities keep their existing style. Historical per-period identity snapshots remain a separate proposal.
- Plan day and elapsed time now accompany a drill-down into purchases and fees without a branch. Only EGP contributes to the outside-expense sum. No ledger migration.
- Temporary Android screenshots from Settings, optional masking, verification with lock, stop on background or sensitive settings. Test native lifecycle, recording, task previews and credential screens with sample records. Masking is not full redaction.
- Clean analysis, 243 Flutter tests passed. Local x86_64 debug APK built with incremental Kotlin compilation disabled for this run. No release or phone installation.

## Android 1.0.4+6 · Group 3 · Identity and Arabic
- Published [v1.0.4](https://github.com/automatechio/My-Money/releases/tag/v1.0.4). Clean analyzer, 239 tests passed, signed APKs and checksums verified. Previous CupertinoIcons build warning persists.
- API 36 x86_64: forced periodic job 7164 on 1.0.3 produced the 1.0.4 notification. Local signed APK upgraded in place, retaining first install time and UpdateCheck wallet. Arabic labels and digits persisted on cold launch per UI Automator. FLAG_SECURE blocks screenshots. Verify visual layout and the full notification download path on a phone.
- Approved mark 3, navy and emerald default, emerald/violet/gold alternatives with separate brightness control. Tabs retain labels. Phosphor duotone and IBM Plex Sans Arabic bundled offline with licenses.
- Settings stores language, digit preference and palette locally. No ledger migration. Review long Arabic names, mixed text, screen readers and reminders on a physical phone. Default branch labels are matched by text and may coincide with custom names.

## Android 1.0.3+5 · Group 2 and Android release delivery
- Published [v1.0.3](https://github.com/automatechio/My-Money/releases/tag/v1.0.3) after clean analysis and 237 passing tests. Verified the SHA-256 digests of all APKs and the checksum file. Older releases backfilled, RC marked prerelease.
- API 36 x86_64 upgraded in place from 4004 to 4005. Original install time and UpdateCheck wallet retained. Settings reported offline in airplane mode and up to date online. Periodic job 7164 completed in the background. Verify an actual newer-version notification and download on the next release. Android build retained the previous CupertinoIcons font warning.
- Home separates wallet totals from the budget. Container details group actions and expose active filter clearing. Category suggestions explain overrides and respect manual choices.
- Settings can check the public GitHub release feed or disable periodic checks. Only Android's update service uses the network. Ledger features remain offline.
- 237 Flutter tests passed. Kotlin comparison checks in tools/tests/ReleaseVersionTest.kt passed. See PROJECT_MAP.md for publishing and resuming a release. Tags are published independently of the manual feature branch push.

## Android 1.0.2+4 · Feedback group 1 - 2026-12-16
- Release build from 52ce8f6 passed analysis, 234 tests and all three APK signature checks. API 36 emulator upgraded from 4003 to 4004 with unchanged first-install time and UpdateCheck wallet. Confirmed blank and preset choices in the installed build. Build warned about CupertinoIcons font, no direct uses found under lib/.
- Plans can start empty, from two editable examples, or from a named on-device template. Save and replace rules independently of earlier plan limits. Template preferences are outside ledger backups. Shared branch metadata remains global.
- Month-end starts from this month's own active branches. Protect prior periods, targeted income, tagged entries and rollover amounts when removing a branch.
- Link an existing untagged income or a positive reconciliation in full, once, in its own period. Unlinking keeps the ledger intact. Mixed adjustments are out of scope.
- Analysis clean and all 234 tests passed. Includes repository rollback, backup round trip and an app widget flow with a 2,000 to 12,000 EGP reconciliation. Physical-device acceptance remains open.

## Android 1.0.1+3 - 2026-12-15
- Extracted plan commands with a concurrent-submit guard and separated backup operations from app lock.
- Restored the Arabic project map. Run release.cmd for versioned signed APKs and release notes in ../Releases.
- Analysis clean, 226 tests passed. Verified signatures, package IDs and version codes for all three APKs.
- API 36 x86_64 emulator upgraded from 4002 to 4003 with the same first install time and UpdateCheck wallet intact. After the process exited, a forced JobScheduler run finished successfully. Check actual notification delivery under power saving on a phone.

## Release candidate - 2026-12-15
- B6-B9: purchase/income keypad, container history, activity search and archive flows.
- C1-C4: paired transfers, fees, reconciliation adjustments and history.
- D2-D7: periods, progress, templates, plans, payday and settings.
- E1-E7: usage views, entry hints, charts, local alerts and month-end review. Alerts are checked on database changes and hourly while the app runs. Android background checks added in 1.0.1.
- F1-F4: lock, privacy, Android document picker and versioned backup validation. Restore validates in a separate database before confirmation and repeats validation in the replacement transaction.
- Automated checks: 225 Flutter tests passed, including a 5,000-entry query fixture, rollover and corrupted backups. Static analysis clean. The fixture verifies correctness, not display frame rate.
- F5/F6: personal Android release build. Physical-device, screen-reader, cold-start, frame-rate, save-latency and full payday-cycle acceptance remain open.

- Signed APKs for ARM64, ARMv7 and x86_64 verified with apksigner. ARM64 is 21.8 MiB. The x86_64 APK installed on a fresh API 36 emulator and displayed Home on first launch and on an offline restart. Emulator cold starts measured 5.666 s and 6.729 s, above the 1.5 s target. Physical phone timing is pending.
- Delivery: sibling path Releases/v1.0.0-rc2 with three APKs and SHA256SUMS.txt.

## Done
- Project cleanup and architecture review - 2026-12-15 - See [project map](../PROJECT_MAP.md) for local archives, release paths, module ownership and follow-ups. Split safety screens, notification service and entry budget query/preview.
- B5 Home tab - 2026-12-13 - Live per-currency totals, container creation and edit access, persisted drag ordering and recoverable errors. Full suite: 189 tests.
- B4 Container form - 2026-12-07 - Create and edit forms, atomic metadata and opening-balance updates, validation and duplicate-submit protection; full suite 180 tests.
- B3 Icon registry and picker - 2026-12-07 - Bundled stable icon keys, accessible colour and icon picker, legacy-value fallback and three theme goldens; full suite 169 tests.
- B2 Entry repository and balance engine — 2026-12-07 — Atomic entry writes, protected linked operations, insufficient-funds checks, paged running-balance queries, and pure calculation.
- B1 Container repository — 2026-12-07 — Atomic creation and opening-balance updates, metadata, archive/restore, ordering, reactive lists and grouped net worth; 11 repository tests.
- A7 Settings persistence — 2026-12-06 — Settings DAO/repository and serialized theme updates use an app-private database; Android emulator confirmed theme persistence after restart.
- A6 App shell and navigation — 2026-12-06 — Four preserved tab stacks, quick actions and temporary live theme selector. Widget tests and Android emulator launch, settings and quick-add sheet verified.
- A5 Database — 2026-12-06 — SQLite schema, seeds, indexes, ledger and active-plan integrity checks; Android window functions and file reopen verified.
- D1 Distribution engine implementation — 2026-12-06 — Exact integer allocation, direct income, typed failures and randomized conservation tests; combined engine checkpoint remains scheduled after D2.
- A4 Core components and gallery — 2026-12-06 — Shared components, theme goldens and interaction tests; release arm64 build checked for absence of the gallery route and labels.
- A3 Design tokens and themes — 2026-12-06 — Added three themes, offline fonts, theme controller, motion and contrast tests. 34 tests passed.
- A2 Core types — 2026-12-06 — Exact signed piastres, basis points, formatting, typed results and failures, clock and UUID contracts. Full suite: 29 tests; both core money files have 100% line coverage.
- A0 Doc sync — 2026-12-06 — Applied Doc fix #1 through #9 across docs/03-data-model.md, AGENTS.md, and docs/05-build-plan.md.
- A1 Project, dependencies and tooling — 2026-12-06 — Created Flutter project rasid (minSdk 24), AGENTS §5 packages, strict analysis_options.yaml, folder skeleton, app_constants.dart, .gitignore, and smoke test.

## Known issues
- Gate A physical-device verification is outstanding — Android phone — low.
- iOS storage channel is implemented but not built or exercised on this Windows host — iOS — medium.

## Decisions log
- 2026-12-07 - Edit container metadata and its actual opening ledger entry in one transaction; read the opening entry separately from current balance.
- 2026-12-07 - B3 uses bundled Flutter Material icons, covers seeded keys and preserves existing valid custom colours until explicitly changed.
- 2026-12-06 — The existing dependency allowlist excludes path-provider packages; obtain app-private database directories through platform channels on Android and iOS.
- 2026-12-06 — Single-branch income is added to its target after distributing by-plan income, so it does not alter other branches. Active-plan checking verifies the combined income total and both computed and effective limits.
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
