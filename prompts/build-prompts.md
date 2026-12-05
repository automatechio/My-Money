Build Prompts: What You Paste Into the Agent

Summary

This is the last file in the kit. It holds every prompt you paste into your AI agent IDE (Antigravity or VS Code with an agent), in the order you use them. You never write prompts from scratch. Copy a block, replace anything in <angle brackets>, paste it, review the result, then move on.

The loop for every ticket: open a fresh chat → paste the Ticket prompt → read the agent's plan → let it build → paste the Self-review prompt → test on your phone → paste the Commit prompt → next ticket.

Order of first use: One-time setup (section 2) → Prompt 0 (orient) → Prompt A0 (doc sync) → Prompt A1 (project) → the standard Ticket prompt for everything else, with the extra lines from section 7 for high-risk tickets.

1. Rules for Working With the Agent

Rule	Why
One ticket per chat session. Start a new chat for each ticket	Long chats fill the agent's memory with old context and it starts making mistakes. The docs and PROGRESS.md carry the memory instead
Use planning mode for M and L tickets (Antigravity: Planning; VS Code: ask for a plan first)	You catch a wrong approach before 20 files are written
Read the plan before saying "go"	Two minutes of reading saves an hour of undoing
Never paste two tickets at once	Diffs become too big to review, and bugs hide in them
Run the app yourself after every ticket	Tests prove logic; only your eyes prove the feel
Commit after every green ticket	You can always roll back to the last good state
If the agent loops or breaks things twice, stop	Use the Recovery prompt (section 12), not "try again"
You own the docs	If the agent wants to change a doc, it proposes; you approve

Model choice: use the strongest reasoning model your IDE offers for L tickets, D1, D2, D5, F4 and every review prompt. A faster model is fine for S tickets.

2. One-Time IDE Setup

Do this once, before Prompt 0.

2.1 Make the agent always read AGENTS.md

Antigravity: open the agent customisation settings, add a workspace rule, and paste the rule below.

VS Code (GitHub Copilot agent mode): create .github/copilot-instructions.md and paste the same rule. Many agents also read AGENTS.md at the root on their own, but the rule makes it certain.

Before every task in this workspace:
1. Read AGENTS.md fully and follow it. It overrides your defaults.
2. Read docs/PROGRESS.md to know what is done and what is next.
3. Work on exactly one ticket from docs/05-build-plan.md at a time.
4. Follow docs/06-coding-standards.md for all code and docs/04-design-system.md for all UI.
5. docs/03-data-model.md is the law for the database. Never invent a field.
6. End every task with the report format in AGENTS.md section 13.
7. Never use double for money. Never write a balance directly. Never add a package that is not listed in AGENTS.md.

2.2 Check your folder

money_app/
  AGENTS.md
  docs/
    01-prd.md
    02-architecture.md
    03-data-model.md
    04-design-system.md
    05-build-plan.md
    06-coding-standards.md
  prompts/
    build-prompts.md

docs/PROGRESS.md doesn't exist yet. The agent creates it in A0.

2.3 Install before starting

• Flutter SDK (latest stable) and run flutter doctor until it has no red items for Android.
• Android Studio (for the SDK and an emulator) or a real Android phone with USB debugging on.
• Git, then run git init in the project folder and make a first commit containing only the docs.

3. Prompt 0: Orient (no code)

Use once, in a fresh chat. The goal is to prove the agent understood the docs before it touches anything.

You are starting a new project. Do not write or change any file in this task.

Read, in order: AGENTS.md, docs/01-prd.md, docs/02-architecture.md, docs/03-data-model.md,
docs/04-design-system.md, docs/05-build-plan.md, docs/06-coding-standards.md.

Then reply with:

1. The app in 3 sentences.
2. The ledger principle and how a container balance is calculated.
3. How money and percentages are stored, with one example of each.
4. The difference between a container and a branch, and why a transfer is not spending.
5. The navigation: tabs, the FAB, and which screens are pushed routes.
6. The three themes and how a token change reaches every screen.
7. The order of milestones A to F and what ticket A0 does.
8. The distribution engine order (fixed, percent, remainder) and the 20,000 EGP golden result.
9. Every contradiction, missing detail or wrong number you found across the docs, as a numbered
   list with file and section. Be strict. Check the arithmetic in every golden example yourself.
10. Any question you need answered before ticket A0.

Keep it under 600 words. No code.

What you check: points 1 to 8 match the docs. Point 9 should find at least the items fixed in A0 below. If it finds something extra and real, add it to the A0 prompt as item 10 before running it.

4. Prompt A0: Doc Sync

Fresh chat. Documentation only.

Do ticket A0 from docs/05-build-plan.md. Documentation edits only. No code, no new files except
docs/PROGRESS.md.

First create docs/PROGRESS.md using the template in docs/05-build-plan.md section 9.

Then make exactly these edits, and nothing else:

1. docs/03-data-model.md section 13: theme_mode enum becomes system | light | dark | midnight_gold,
   default 'dark'. Schema version stays 1 (pre-release edit).
2. docs/03-data-model.md section 12.3: add seed branch "Bills" (kind bills, mode fixed).
3. docs/03-data-model.md section 12.3: every fixed seed branch gets limit_value 0 instead of NULL.
   Add a note: the editor shows a value of 0 as "Set amount".
4. docs/03-data-model.md sections 5 and 11: add the rule that the repository generates entry and
   plan_income IDs first and runs PRAGMA defer_foreign_keys = ON inside the transaction, because
   entries.plan_income_id and plan_incomes.entry_id reference each other.
5. docs/03-data-model.md section 19.1: add the same defer_foreign_keys rule for backup import and
   state that the listed table order is the preferred order, not a guarantee.
6. AGENTS.md section 15: replace the hard-delete line with "No hard deletes of user financial data
   in the MVP."
7. AGENTS.md: replace the shorthand paths lib/core/money.dart with lib/core/money/money.dart and
   lib/core/strings.dart with lib/core/strings/app_strings.dart (see docs/06-coding-standards.md
   section 3).
8. docs/05-build-plan.md ticket D1: the 103.75% example overage is wrong. 3.75% of 2,000,000
   piastres = 75,000 piastres = 750 EGP. Replace "150000 piastres" with "75000 piastres".
9. AGENTS.md section 16 "Pace": the safe-per-day rule includes today (docs/02-architecture.md
   section 13). Day 12 of 31 leaves 20 days including today, so safe per day =
   (500000 - 320000) / 20 = 9000 piastres = 90.00 EGP/day. Replace the 19-day / 9473 example
   with this, and keep "elapsed = 12/31 = 3870 bp (rounded down)". Also update the note under
   ticket D2 in docs/05-build-plan.md to say the golden value is 9000.

Log each edit as one line under "Decisions log" in docs/PROGRESS.md, numbered Doc fix #1 to #9.
Set "Next ticket: A1".

Report using AGENTS.md section 13. Under "Doc issues" list anything else you noticed but did NOT fix.

What you check: open each edited section and read it yourself. This is the last time the docs change without a ticket.

5. Prompt A1: Project Setup

Fresh chat. Replace <your.org> with a reverse domain you control or any unique name, for example com.yourname.

Do ticket A1 from docs/05-build-plan.md only.

Details:
- Create the Flutter project in the current folder with package name rasid and org <your.org>.
  Keep AGENTS.md, docs/ and prompts/ untouched.
- Add only the packages in AGENTS.md section 5. Use current stable versions that are compatible
  with each other. Show me the final dependencies and dev_dependencies blocks.
- Use the analysis_options.yaml from docs/06-coding-standards.md section 23. If any rule name does
  not exist in the current lints version, tell me which and remove only that one.
- Create the folder skeleton from docs/02-architecture.md section 5 with .gitkeep files.
- Create lib/core/constants/app_constants.dart.
- Add a .gitignore covering the items in docs/06-coding-standards.md section 19.
- Record in docs/PROGRESS.md: generated-code policy (commit generated files), Android minSdk you
  chose and why.

Before writing files, give me your plan in under 10 lines and wait for my "go".

Finish with: the exact commands I run to verify, and the AGENTS.md section 13 report.

6. The Standard Ticket Prompt (use for every ticket from A2 on)

This is your main tool. Fresh chat each time. Replace <ID> with the ticket, for example B2.

Do ticket <ID> from docs/05-build-plan.md. Only this ticket.

Step 1 — Read: AGENTS.md, docs/PROGRESS.md, ticket <ID>, and the doc sections the ticket
references. Read only the code files this ticket touches plus their direct imports.

Step 2 — Plan (then STOP and wait for my "go"):
- Files you will create (+) and modify (~).
- The approach in 3 to 6 bullets.
- The tests you will write, named as behaviour sentences.
- Any assumption, written as "Assumption: ...".
- Anything in the docs that conflicts with the ticket.
If the plan touches the schema, migrations, deletes, or balance logic beyond what the ticket
says, ask me first.

Step 3 — Build after I say go:
- Write tests with the code.
- Follow docs/06-coding-standards.md. UI follows docs/04-design-system.md: tokens only,
  shared components, three themes, RTL-safe, reduced motion, four screen states.
- Run: dart format . , flutter analyze , flutter test. Fix until all are clean.
- Run the forbidden-pattern searches in docs/06-coding-standards.md section 22 and show results.

Step 4 — Report in the AGENTS.md section 13 format, update docs/PROGRESS.md, and tell me exactly
what to tap on the phone to see this ticket working.

Do not start the next ticket.

For S tickets you can skip the wait: replace "STOP and wait for my go" with "then continue without waiting".

7. Extra Lines for High-Risk Tickets

Add the matching block to the end of the Standard Ticket prompt. These tickets hold the money logic, so they get stricter instructions.

A2: Money and core types

Extra for A2:
- Money.parse must never pass through double. Show me the parse function and explain each step.
- Table tests must include: "125" -> 12500, "125.5" -> 12550, "125.50" -> 12550, "0.01" -> 1,
  "125,50" -> 12550, and failures for "", "abc", "1e5", "12.345", "-5" (purchase input is positive),
  "1.2.3", " ".
- BasisPoints tests: 2500 bp of 2000000 = 500000; 3333 bp of 100 = 33; 0 bp = 0; 10000 bp = same.

A3: Tokens and themes

Extra for A3:
- Show me the AppColorScheme contract and confirm all three themes implement every member.
- The contrast test must print the lowest contrast pair per theme with its ratio.
- After building, change radiusMd temporarily and confirm nothing outside core/theme needed editing.
  Revert it and say so in the report.

A4: Component library and gallery

Extra for A4:
- Build A4a only in this session. A4b gets its own session.
- Every component starts with the doc comment template from docs/06-coding-standards.md 13.3.
- The /_gallery route must not exist in release builds. Show how you guarantee that.
- Golden tests: one per component per key state per theme. List the golden files created.

A5: Database

Extra for A5:
- Compare every table you create with docs/03-data-model.md column by column, and print a
  table: table | columns in doc | columns in code | match yes/no.
- Partial indexes go in migration custom statements with a comment citing the data-model section.
- Report the bundled SQLite version and whether window functions work, with the test that proves it.

B2: Entry repository

Extra for B2:
- Use the transaction template from docs/06-coding-standards.md 10.3 exactly (the _Abort pattern).
- _recomputeBalance must be the only code that writes cached_balance. Show the search proving it.
- Randomised test: fixed seed, 200 random purchases/incomes/edits/deletes on 3 containers,
  then assert cached_balance == SUM for every container after every step.
- Prove rollback: force a failure after the insert and assert the entry and balance are unchanged.

C1: Transfers

Extra for C1:
- All sides (transfer_out, transfer_in, fee) share one transfer_group_id and are written in one
  transaction. Show the test where the second write fails and nothing is saved.
- Assert: Visa 1,000,000 and Wallet 50,000; transfer 200,000 with fee 1,000 ->
  Visa 799,000, Wallet 250,000, combined total down by exactly 1,000.
- Run the transfer integrity query (data-model 17.3) at the end of each test.

C3: Rebalance

Extra for C3:
- The difference is recomputed inside the transaction. Write the "stale screen" test: open with
  balance 124000, insert a 1000 purchase from another path, then reconcile to 119000;
  the stored expected_balance must be 123000 and the entry -4000.
- Zero difference: reason checked_ok, no entry, last_reconciled_at updated.

D1: Distribution engine

Extra for D1:
- Pure Dart: show the import list of distribution_engine.dart. Only core and domain imports allowed.
- Required results:
  20,000 EGP: Rent 500000, Subscriptions 65000, Savings 400000, Food 500000, Transport 200000,
  Fun 335000, sum 2000000.
  20,001.37 EGP (2000137) with a remainder branch: sum of limits == 2000137.
  Branches summing to 103.75% at 2000000: failure with overage exactly 75000.
  Two remainder branches: failure. No remainder: unassigned == income - assigned.
  Zero income: no division by zero; percent limits 0.
- Property test, fixed seed, 1,000 random plans: with a remainder branch the sum always equals
  income; without one, sum + unassigned equals income; no limit is ever negative.
- If a test fails, fix the engine. Never edit the expected number.

D2: Period calculator and branch progress

Extra for D2:
- Period examples: start day 1 on 12 Dec 2026 -> 1 Dec to 31 Dec; start day 25 on 12 Dec 2026 ->
  25 Nov to 24 Dec; start day 25 on 28 Dec 2026 -> 25 Dec to 24 Jan 2027.
- Golden progress: limit 500000, used 320000, today = day 12 of a 31-day period ->
  progressBp 6400, elapsedBp 3870, ahead of pace, safePerDay 9000 (today included, 20 days).
- Boundaries: first day, last day (safe = remaining / 1), day after end (safe 0), zero limit with
  usage (state over), usage exactly at 7000, 8000, 10000 bp, negative usage from refunds.

D5: Plan repository

Extra for D5:
- Adding plan income writes the income entry, the plan_incomes row, total_income and all limits
  in one transaction with PRAGMA defer_foreign_keys = ON. Show the rollback test where the
  engine returns over-allocation and nothing is saved.
- Bonus 300000 "by_plan" on the 20,000 example: Savings 460000, Food 575000, Transport 230000,
  Rent and Subscriptions unchanged, Fun absorbs the rest; sum 2300000.
- Bonus 300000 "single_branch" to Savings: only Savings grows by 300000.
- Editing a branch template does not change a closed plan's limits.

E1: Branch usage

Extra for E1:
- Show EXPLAIN QUERY PLAN for the branch usage query and confirm the branch index is used.
- Tests: a purchase on the 24th with start day 25 counts in the previous plan; a container-to-
  container transfer changes no Spend branch; a refund tagged to Food reduces Food usage.

E7: Month-end

Extra for E7:
- Food limit 500000, used 440000, rule rollover -> next plan Food carried_in +60000.
- Fun overspent by 43000, rule rollover -> next plan Fun carried_in -43000.
- move_to_savings creates a real transfer into the linked container in the same transaction.
- After close, editing that plan's limits returns a failure.

F4: Backup restore

Extra for F4:
- Validation runs fully before any write. Import is one transaction with deferred foreign keys.
- Round-trip test on a fixture with 4 containers, 2,000 entries, transfers, reconciliations,
  2 plans: balances, branch usage and limits identical after export -> wipe -> import.
- Five corrupted files (bad JSON, unknown enum, missing opening entry, unpaired transfer,
  future version): each fails and the existing database is byte-for-byte unchanged in content.

8. Self-Review Prompt (after every ticket, same chat)

Paste this after the agent reports Done, before you test.

Review your own diff for ticket <ID> as a strict senior reviewer.

Go through docs/06-coding-standards.md section 21 line by line and mark each item pass/fail
with the file:line that proves it. Then answer:
1. Which line of this diff is most likely to have a bug, and why?
2. Which case did your tests not cover?
3. Is any name unclear to a new developer reading this for the first time?

Fix only real failures you found, rerun format/analyze/test, and give me a short list of what
changed. Do not add features.

9. Commit Prompt

Write the git commit(s) for ticket <ID> following docs/06-coding-standards.md section 19.
Group the changes into at most 3 conventional commits (feat/test/docs/refactor/fix) with the
ticket ID. Show the commands. Confirm no secrets, keystores, backup files or coverage folder
are staged.

10. Resume Prompt (start of a new day or after a break)

We are resuming the project. Read AGENTS.md and docs/PROGRESS.md.
Tell me in under 8 lines: the last finished ticket, the next ticket, open known issues,
and anything in PROGRESS.md that looks inconsistent with the code (check git log and the files
listed for the last ticket). Do not write code.

11. Gate and Milestone Prompts

11.1 Milestone review (after the last ticket of each milestone)

Milestone <A|B|C|D|E|F> is complete. Do a full review of all code written in it. No code changes.

Report:
1. Every place that uses double/num for money, writes a balance directly, writes multiple rows
   outside a transaction, calls DateTime.now() outside the clock, or imports Drift outside data/.
2. Duplicated logic or duplicated widgets that should be one shared component.
3. Raw design values, inline strings, or left/right layout in widgets.
4. Missing tests for failure and rollback paths.
5. Files over 400 lines or functions over 40 lines.
6. The 5 most important fixes, ranked, with file:line.

Then run the integrity queries from docs/03-data-model.md section 17 on a test database
seeded with realistic data and show the results.

Fix findings with the Bug-fix prompt (section 13), one finding per session.

11.2 Gate test script

Write me a manual test script for Gate <A-F> from docs/05-build-plan.md.
Numbered steps I perform on my Android phone, each with the exact expected result (numbers
included). Use realistic Egyptian data: Wallet 1,500 EGP, Home Vault 30,000 EGP,
Vodafone Cash 800 EGP, CIB Visa 12,000 EGP. Keep it under 25 steps. No code.

11.3 Engine checkpoint (before Milestone E)

Run only the domain engine tests (flutter test test/domain) and paste the full output.
Confirm, with the test names that prove each:
- 20,000 EGP example gives 500000/65000/400000/500000/200000/335000.
- 2000137 piastres loses no piastre.
- 103.75% is rejected with overage exactly 75000.
- Golden progress gives 6400 bp, 3870 bp, ahead of pace, 9000 per day.
If anything fails, fix the engine, not the test, and explain the cause.

12. Recovery Prompt (agent stuck, looping or breaking things)

Use when the same error appears twice, or the agent starts editing files outside the ticket.

Stop. Do not change any more files.

1. List every file you changed in this session.
2. Explain in plain words what you were trying to do and why it keeps failing.
3. Give two different approaches to fix it, with the trade-off of each.
4. Tell me if we should revert to the last commit (git restore / git reset) and restart the
   ticket with a smaller scope.

Wait for my choice.

If the answer is still confused, run git restore . yourself, open a fresh chat, and restart the ticket with the Split prompt.

13. Bug-Fix Prompt

Bug: <what you did, step by step>
Expected: <what should happen, with numbers>
Actual: <what happened, with numbers or the error text>
Screen/ticket area: <e.g. Rebalance, C3>

Follow AGENTS.md section 10.7:
1. Find the root cause and explain it in 3 lines before fixing.
2. Write a failing test that reproduces it. Show it failing.
3. Fix the code (never the correct test). Show the test passing.
4. Search for the same mistake elsewhere and list any other place it occurs.
5. Run format, analyze and the full test suite. Add the bug to "Known issues" as fixed in
   docs/PROGRESS.md with the date.

14. Split-Ticket Prompt

Ticket <ID> is too big to review in one go. Do not write code.
Propose a split into 2 or 3 sub-tickets (<ID>a, <ID>b, ...), each with goal, files, tests and
acceptance, where each one leaves the app building and tests green. Add the split to
docs/05-build-plan.md under the original ticket and to docs/PROGRESS.md, then stop.

15. Change Prompts (when you want something different)

15.1 Schema change

I want this data change: <describe it, e.g. add an optional "goal amount" to containers>.
Follow docs/06-coding-standards.md section 10.5 and AGENTS.md 10.6:
1. Propose the exact edit to docs/03-data-model.md (columns, types, defaults, indexes) and the
   new schema version. Wait for my approval.
2. After approval: update the doc and its version history, write the migration test first,
   then the migration, update mappers/backup format if needed, and prove existing data and
   balances are unchanged.

15.2 Design change (token or component)

Design change: <e.g. make cards more rounded and the accent slightly bluer in Dark only>.
1. Tell me which tokens (tier and name) or which component variant this touches, per theme.
2. Make the change only in core/theme or the one shared component file.
3. Prove no feature screen needed editing (show git diff --stat).
4. Update the goldens on purpose, list them, and add a row to the changelog in
   docs/04-design-system.md section 15.

15.3 New feature idea mid-build

New idea: <describe it>. Do not build it.
Add it to a "Parking lot" section at the bottom of docs/PROGRESS.md with: one-line description,
which docs it would touch, rough size (S/M/L), and whether it needs a schema change.

16. UI Quality Prompts

16.1 Design QA for a screen

Design QA for <screen name>. No code yet.
Check it against docs/04-design-system.md like a senior product designer:
hierarchy (is the main number and the one primary action obvious in 2 seconds?), spacing on the
4pt scale, type styles, colour use (red only for over-budget/errors), all states (loading, empty,
error, data), every required micro-interaction from section 6.3, reduced motion, RTL, 1.3x text,
and all three themes. List issues by severity with the fix for each, then wait for my go.

16.2 Accessibility pass

Accessibility pass for <screen or flow>: semantics labels on every icon button, text summaries on
bars/donut/jar, tap targets ≥ 48dp, contrast in all themes, focus order, no state shown by colour
alone. Fix issues, add a widget test that checks the semantics, and report.

17. Learning Prompt (understand the code yourself)

Use it any time you want to understand what was built. It doesn't change files.

Explain <file or feature> to me as if I'm a junior developer joining the project.
1. What it does in 3 sentences.
2. How data flows through it, from the user's tap to the database and back to the screen.
3. The 3 most important lines and why they matter.
4. What would break if someone removed the transaction / changed the money type here.
No code changes.

18. Release Prompt (ticket F6)

Prepare the release for ticket F6.
1. Run a profile build and measure: cold start, saving a purchase, scrolling 5,000 entries.
   Compare with the budgets in AGENTS.md section 8 in a table.
2. Confirm: no sensitive logs in release, /_gallery absent, airplane mode works end to end.
3. Show me how to create a signing key and key.properties (kept out of git), then build:
   flutter build apk --release --split-per-abi. Report the arm64 APK size.
4. Write the steps to install the APK on my phone and to run the 30-day validation from
   docs/01-prd.md section 16.

19. Which Prompt When

Situation	Use
Very first session	Section 2 setup, then Prompt 0
Docs need syncing	Prompt A0
Starting any ticket	Standard Ticket prompt (section 6) + section 7 block if listed
Agent says Done	Self-review (8), test on phone, Commit (9)
New day	Resume (10)
End of a milestone	Milestone review (11.1) + Gate script (11.2)
Before Milestone E	Engine checkpoint (11.3)
Something is wrong	Bug-fix (13)
Agent looping	Recovery (12)
Ticket too big	Split (14)
Want to change data, design or add an idea	Change prompts (15)
Screen looks off	Design QA (16.1)
Want to understand code	Learning (17)
Ready to ship	Release (18)

20. Next Steps

1. Create this file at prompts/build-prompts.md and commit all seven docs: git add . && git commit -m "docs: build kit v1".
2. Do the one-time setup in section 2 (rule, Flutter, emulator or phone).
3. Paste Prompt 0 in a fresh chat. Compare its contradiction list with the A0 items.
4. Paste Prompt A0, read every edited section yourself, commit.
5. Paste Prompt A1, approve the plan, run the app, commit. From then on, run the ticket loop: Ticket prompt → Self-review → phone test → Commit.