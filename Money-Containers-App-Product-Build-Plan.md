# Money Containers App: Product & Build Plan

## Summary
**Goal:** A personal money app where every place your money really sits is its own "container": wallet, vault, Vodafone Cash, Visa, bank account. Each container has its own balance, its own log, quick purchase entry and a **rebalance** tool that makes the app match the real amount. On top of that, a **monthly Income Plan** splits each salary into named **branches** (Save, Food, Subscriptions, Fun) with limits set as a percentage or a fixed amount, then tracks every purchase against those limits with progress bars, a pace marker and a daily "safe to spend" figure.

**Recommendation:** Build an offline-first mobile app with **Flutter + SQLite (Drift)**. Use a ledger design: the app never edits a balance directly. Every change is a logged entry, and the balance is calculated from those entries. Branches work the same way: a branch never stores a "spent" number, it adds up the entries tagged to it, so the budget view is always accurate.

**Key numbers:** an MVP of 10 screens, 7 database tables and about 7–8 weeks of part-time work for one developer. Phase 2 (reports, recurring entries, cloud backup) adds about 4 weeks.

**Assumptions:** one user, Android first (iOS possible later from the same code), Egyptian pound (EGP) as the default currency, no bank connections (everything is entered by hand), and a plan period that follows the calendar month by default (you can change the start day to match your payday).

---

## 1. Core Concepts

| Concept | What it means | Example |
|---|---|---|
| **Container** | A real place where money sits | "My Wallet", "Home Vault", "Vodafone Cash", "CIB Visa" |
| **Entry (transaction)** | One movement of money in or out of a container | Bought groceries, 350 EGP from Wallet |
| **Log** | The list of all entries for one container, newest first | Wallet log |
| **Purchase** | An entry that takes money out of a container | Coffee 85 EGP |
| **Income** | An entry that adds money to a container | Salary 20,000 EGP to Visa |
| **Transfer** | Money moved between two of your containers (two linked entries) | ATM withdrawal: Visa → Wallet, 2,000 EGP + 10 EGP fee |
| **Rebalance** | You enter the real amount, and the app records the difference as an adjustment | App says 1,240, wallet really has 1,190, so a −50 adjustment is recorded |
| **Archive** | Hide a container you no longer use, but keep its history | Old bank card you closed |
| **Income Plan** | One month's plan: the income you received and how you split it | December 2026 plan: 20,000 EGP |
| **Branch** | A named slice of the month's income with a limit | "Food": 25% = 5,000 EGP |
| **Limit mode** | How a branch's limit is set: percentage, fixed amount, or "whatever is left" | Rent fixed 5,000; Savings 20%; Fun = remainder |

**The golden rule:** a container's balance = opening amount + the sum of all its entries. You never type over a balance. This means:
- Every container's log fully explains its balance.
- A rebalance is just one more entry, so you can always see when and why the app drifted from reality.
- Deleting or editing an entry automatically corrects the balance.

**Containers vs branches:** containers answer "**where** is my money?" Branches answer "**what** is this money for?" They are independent on purpose. Your Food branch can be spent from the Wallet on Monday and from the Visa on Tuesday, and both purchases count toward Food. Moving cash from Visa to Wallet changes containers but not branches, so it never counts as spending.

---

## 2. Feature Scope

### 2.1 Containers
- **Create** with: name (required, max 30 characters), icon (from a set of about 40 icons plus a colour), type (Cash, Bank, Card, Mobile wallet, Savings, Other), start amount, description (optional, max 200 characters), currency (default EGP).
- **Edit** name, icon, colour and description at any time.
- **Edit start amount:** this changes the "Opening balance" entry, so the log stays consistent. Show a warning: "This changes all balances after this date."
- **Reorder** containers on the home screen by drag and drop.
- **Allow negative balance** toggle: off for cash and vault, on for credit cards.
- **Archive:**
  - If the balance is not zero, ask first: "Transfer the remaining 340 EGP to another container, or archive anyway?"
  - Archived containers drop out of the home screen and the total, and accept no new entries.
  - An "Archived" section lets you view the log and **restore** the container.
  - Permanent delete is only allowed from the archive and needs typed confirmation. Optional in the MVP.

### 2.2 Per-container log
- Entries grouped by day, with each day's net total.
- Each row shows the icon by type, title, category, amount (red for out, green for in, grey for adjustment) and the balance after that entry (running balance).
- Filters: type (purchase / income / transfer / adjustment), date range, category. Text search on title and note.
- Tap an entry to view, edit or delete it. A deleted entry can be undone for 5 seconds with a snackbar.

### 2.3 New purchase (and income)
The most-used action, so it has to be fast: **3 taps and an amount**.
- Fields: amount (numeric keypad opens first), title, category, **branch**, date and time (defaults to now), note, optional receipt photo.
- The "From" container defaults to the container you are viewing, and can be changed.
- **Branch is picked for you:** each category maps to a default branch (Food → "Food", Transport → "Transport", Fees → "Spending"). You can change it with one tap. Entries with no branch show as "Unplanned" in the plan.
- **Live budget hint** under the amount while you type: "Food: 1,800 left → 1,715 after this". It turns amber when the purchase takes the branch past 80% and red past 100%.
- "Save & add another" button for logging several items after a shopping trip.
- Quick-add from the home screen: a floating button, then pick a container, then enter the amount.
- Income uses the same form with the direction switched. Income can be marked as **"Add to this month's plan"** (see 2.8) or saved as plain income (a refund or a gift you don't want to budget).

### 2.4 Transfer between containers
Needed for real life: ATM withdrawals, topping up Vodafone Cash, putting cash in the vault.
- Fields: from, to, amount, fee (optional), date, note.
- This creates **two linked entries**: transfer_out (amount + fee) in the source and transfer_in (amount) in the destination. The fee is logged with the category "Fees".
- Editing or deleting one side updates or deletes both.

### 2.5 Rebalance (reconcile with reality)
Flow:
1. Tap **Rebalance** on a container.
2. The app shows: "App balance: 1,240.00 EGP".
3. You type the real amount you counted or checked: 1,190.00.
4. The app shows the difference: **−50.00 EGP**.
5. You choose how to record it:
   - **Log as a forgotten purchase** (opens the purchase form with 50 pre-filled). Best for accuracy.
   - **Record as an adjustment** with a reason: Forgotten expense, Bank/wallet fee, Interest/cashback, Lost/found money, Unknown.
6. The adjustment entry is saved, and the container is marked "Last rebalanced: 5 Dec 2026".

Extras:
- If the difference is zero, it still saves a "Checked ✓" record, so you know the container was verified on that date.
- Each container shows a reminder badge when it hasn't been rebalanced in X days (default 14, configurable).
- A rebalance history list for each container shows the date, expected amount, actual amount and difference.

### 2.6 Home screen
- **Total net worth** across active containers. You can exclude a container from the total, for example a credit card.
- A card for each container: icon, name, balance, last activity, rebalance badge.
- Floating button for: Purchase / Income / Transfer.

### 2.7 Security and safety (MVP)
- App lock with a PIN or fingerprint.
- Hide balances toggle (shows •••• until you tap).
- Local backup: export the database file or JSON to phone storage or Google Drive by hand.

---

### 2.8 Monthly Income Distribution (Income Plan and Branches)

**Purpose:** when your salary arrives, you decide once how it's split, then the app watches every purchase and shows how each branch is doing.

#### Step 1: Receive the income
1. Open **Income Plan** from the home screen card or the bottom navigation.
2. Tap **"I got paid"**, then enter the amount (e.g. 20,000 EGP), pick the container it lands in (e.g. CIB Visa), the date and a label ("December salary").
3. This creates a normal **income entry** in that container, so the container balance and log update right away, and it links the entry to the month's plan.
4. Extra income later in the month (freelance, bonus) is added the same way. You then choose:
   - **Distribute with the plan:** the total income grows and the percentage branches grow with it.
   - **Send to one branch:** e.g. the whole 3,000 EGP bonus goes to "Savings".

#### Step 2: Build branches
Each branch has:
| Field | Options | Example |
|---|---|---|
| Name | Free text, max 25 characters, rename any time | "Food & Groceries" |
| Icon + colour | Same picker as containers | 🛒 green |
| Kind | **Spend**, **Save**, **Bills/Subscriptions**, **Debt** | Spend |
| Limit mode | **Percentage**, **Fixed amount**, **Remainder** | Percentage |
| Limit value | % (0.01 precision) or EGP amount | 25% |
| Linked container (optional) | Where this money should sit | Savings → Home Vault |
| Month-end rule | Roll over leftover / Move leftover to Savings / Reset to zero | Roll over |
| Alert at | % of limit, default 80% | 80% |

A **% / EGP toggle** sits right on each branch row. Switching it converts the value live: 25% of 20,000 becomes 5,000 EGP, and back again.

#### Step 3: The distribution engine
The engine calculates every branch limit in this order:
1. **Fixed branches** take their exact amount.
2. **Percentage branches** take their % of the **total income** (not of what's left, so "20% savings" always means 20% of your salary).
3. **The Remainder branch** (only one allowed) gets whatever is left.
4. If there's no remainder branch and money is left, it shows as an **"Unassigned: 1,200 EGP"** chip with a one-tap "Assign" button.
5. If the branches add up to more than the income, Save is blocked and the app says exactly by how much: "Over by 750 EGP (3.75%)". It also suggests the fix, e.g. reduce Fun or Food.
6. Everything is calculated in piastres and rounded down. Leftover piastres go to the remainder branch, or to the largest branch if there is no remainder branch.

**Worked example: 20,000 EGP salary**
| Branch | Kind | Mode | Value | Limit (EGP) |
|---|---|---|---|---|
| Rent | Bills | Fixed | 5,000 | 5,000 |
| Subscriptions | Bills | Fixed | 650 | 650 |
| Savings | Save | % | 20% | 4,000 |
| Food | Spend | % | 25% | 5,000 |
| Transport | Spend | % | 10% | 2,000 |
| Fun | Spend | Remainder | — | 3,350 |
| **Total** | | | | **20,000** |

Next month, the salary is 22,000: the plan is copied from the template, fixed branches stay the same, percentage branches recalculate (Savings becomes 4,400, Food 5,500), and Fun absorbs the rest (3,750). Zero re-typing.

#### Step 4: Templates
- The first plan you build is saved as your **default template**.
- Each new month opens with "Start December plan from template?" You can accept, edit it or start empty.
- Changes to one month's limits don't touch past months. Each month keeps a snapshot, so history stays honest.

#### Step 5: Monitoring (how branches count)
| Branch kind | What counts as "used" | Shown as |
|---|---|---|
| **Spend** | Purchases tagged to the branch in the plan period, minus refunds (income tagged to the branch) | Spent / limit |
| **Save** | Transfers into the linked container (e.g. Visa → Vault) tagged to the branch, or manual "mark as saved" | Funded / target |
| **Bills/Subscriptions** | Purchases tagged to the branch. Optional checklist of expected items (Internet 450, Gym 200) | Paid items / total items |
| **Debt** | Purchases or transfers tagged as debt payments | Paid / limit |

Rules:
- Transfers between your own containers never count as spending.
- A negative rebalance with reason "Forgotten expense" asks which branch to charge (default "Unplanned").
- Editing or deleting an entry updates the branch numbers immediately, because nothing is stored. It's always summed from entries.

#### Step 6: Visual design (how it looks)
**Plan overview (top of the screen)**
- A **donut ring** split into branch colours, sized by limit. Each slice fills from light to solid colour as it's used, so one glance shows the whole month. The centre shows "Left this month: 8,420 EGP".
- Under it: "Day 12 of 31 · 39% of the month gone · 46% of budget used."

**Branch cards (one per branch)**
- **Progress bar** with a thin vertical **pace marker** showing where you "should" be today. If day 12 of 31 = 39% and Food is at 64%, the bar runs past the marker and the card says "Ahead of pace by 1,250 EGP".
- **Colour states:** green under 70%, amber 70–90%, red 90–100%, and **overspent** past 100%: the bar overflows the card edge with a red striped section showing the excess ("+430 over").
- **Safe to spend per day:** remaining ÷ days left. Food has 1,800 left with 19 days to go, so "≈ 94 EGP/day".
- **Save branches** look like a **jar or vault that fills up** (liquid animation), with a check mark when the target is reached.
- **Subscriptions** show as **chips** that flip from grey to ticked as each one is paid: "4 of 6 paid".
- **Debt** shows as a bar that shrinks toward zero.

**Smart alerts (local notifications, no internet needed)**
- At the alert threshold: "Food is at 80% with 14 days left."
- Overspent: "Fun is 430 EGP over. Cover it from Food or roll it into next month?"
- Pay day: "December salary received? Open your plan."
- 3 days before month end: "1,900 EGP unspent across 3 branches. Move it to Savings?"

**Month-end summary card**
- A score like "4 of 6 branches on budget", a total saved figure, the biggest overspend, and a comparison to last month ("Food −12% vs November").
- Then the month-end rules run with your confirmation: leftovers roll over, move to Savings or reset; overspend is either absorbed or deducted from next month's same branch.

#### Step 7: Plan period
- Default: calendar month (1st to last day).
- Setting: **"My month starts on day __"** (e.g. 25 if you're paid on the 25th), so the plan follows your salary cycle instead of the calendar.

## 3. Data Model

Store money as **integers in minor units** (piastres): 125.50 EGP is stored as 12550. This avoids floating-point rounding errors.

### containers
| Field | Type | Notes |
|---|---|---|
| id | UUID | Primary key |
| name | text | Required, unique among active containers |
| icon | text | Icon key |
| color | text | Hex |
| type | enum | cash, bank, card, mobile_wallet, savings, other |
| description | text | Optional |
| currency | text | "EGP" by default |
| allow_negative | bool | True for credit cards |
| include_in_total | bool | Default true |
| sort_order | int | For the home screen order |
| is_archived | bool | Default false |
| archived_at | datetime | Null if active |
| last_reconciled_at | datetime | Updated on each rebalance |
| created_at / updated_at | datetime | |

### entries
| Field | Type | Notes |
|---|---|---|
| id | UUID | Primary key |
| container_id | UUID | Foreign key to containers |
| kind | enum | opening, purchase, income, transfer_out, transfer_in, fee, adjustment |
| amount | int | **Signed**: negative = money out, positive = money in |
| title | text | "Groceries", "Opening balance" |
| category_id | UUID | Optional |
| branch_id | UUID | Optional, foreign key to branches. Null = "Unplanned" |
| plan_income_id | UUID | Set when this income entry is part of a monthly plan |
| note | text | Optional |
| occurred_at | datetime | When it happened in real life; also decides which plan period the entry counts in |
| transfer_group_id | UUID | Links both sides of a transfer |
| reconciliation_id | UUID | Set if the entry came from a rebalance |
| attachment_path | text | Receipt photo, optional |
| created_at / updated_at | datetime | |
| deleted_at | datetime | Soft delete |

### reconciliations
| Field | Type | Notes |
|---|---|---|
| id | UUID | |
| container_id | UUID | |
| expected_balance | int | App balance at that moment |
| actual_balance | int | What you counted |
| difference | int | actual − expected |
| reason | enum | forgotten_expense, fee, interest, lost_found, unknown, checked_ok |
| note | text | |
| created_at | datetime | |

### categories
| Field | Type | Notes |
|---|---|---|
| id | UUID | |
| name | text | Food, Transport, Bills, Shopping, Health, Fees, Salary, Other |
| icon / color | text | |
| direction | enum | out, in, both |
| is_archived | bool | |

**Balance query:** `SELECT SUM(amount) FROM entries WHERE container_id = ? AND deleted_at IS NULL`. The opening balance is an entry, so no extra field is needed. For speed, cache the balance on the container row and recalculate it inside the same database transaction whenever an entry changes.

---

### branches (the reusable definition, your template)
| Field | Type | Notes |
|---|---|---|
| id | UUID | |
| name | text | Renameable |
| icon / color | text | |
| kind | enum | spend, save, bills, debt |
| limit_mode | enum | percent, fixed, remainder |
| limit_value | int | Percent in **basis points** (2500 = 25.00%), fixed in piastres, null for remainder |
| linked_container_id | UUID | Optional (e.g. Savings → Vault) |
| month_end_rule | enum | rollover, move_to_savings, reset |
| alert_at_bp | int | Default 8000 (80%) |
| sort_order | int | |
| is_archived | bool | |

### monthly_plans
| Field | Type | Notes |
|---|---|---|
| id | UUID | |
| period_start / period_end | date | Based on the "month starts on day" setting |
| total_income | int | Cached sum of plan incomes |
| status | enum | draft, active, closed |
| closed_at | datetime | Set after the month-end summary is confirmed |

### plan_branch_limits (the monthly snapshot)
| Field | Type | Notes |
|---|---|---|
| id | UUID | |
| plan_id | UUID | |
| branch_id | UUID | |
| limit_mode / limit_value | enum / int | Copied from the branch, editable for this month only |
| computed_limit | int | Engine result in piastres |
| carried_in | int | Rollover or overspend from last month (+ or −) |
| effective_limit | int | computed_limit + carried_in |

### plan_incomes
| Field | Type | Notes |
|---|---|---|
| id | UUID | |
| plan_id | UUID | |
| entry_id | UUID | The real income entry in a container |
| distribution | enum | by_plan, single_branch |
| target_branch_id | UUID | Only when distribution = single_branch |

### category_branch_map
| Field | Type | Notes |
|---|---|---|
| category_id | UUID | |
| branch_id | UUID | Default branch suggested in the purchase form |

**Branch usage query:** `SELECT SUM(-amount) FROM entries WHERE branch_id = ? AND occurred_at BETWEEN period_start AND period_end AND kind IN ('purchase','fee','adjustment','income') AND deleted_at IS NULL`. Purchases are negative, so they add to "used"; refunds tagged to the branch are positive, so they reduce it. Save branches sum `transfer_in` entries in the linked container instead.

## 4. Business Rules

1. You can't save a purchase or transfer that would push a container below zero unless `allow_negative` is on. Show "Wallet only has 120 EGP" and offer "Save anyway" or "Rebalance first".
2. Archived containers can't receive or send entries.
3. A transfer's two entries are always created, edited and deleted together in one database transaction.
4. Every container has exactly one opening entry, created when the container is made. Its amount can be 0.
5. Rebalance entries can be deleted, but doing so also removes the matching reconciliation record.
6. Entries dated in the past are allowed. The running balance is calculated by `occurred_at` order, not by creation order.
7. Mixed currencies are not added into one total in the MVP. Show a total for each currency.
8. Only **one active plan per period**, and only **one remainder branch per plan**.
9. A plan can't be saved if fixed + percentage branches exceed total income. The engine shows the exact overage.
10. Percentage branches always use **total plan income** as their base. Fixed branches never change when income changes.
11. Branch spending is never stored. It is always summed from entries, so edits and deletes are reflected immediately.
12. Transfers between containers never count against Spend branches; they only count toward Save branches when they go into the linked container and are tagged.
13. Deleting a plan income entry recalculates all percentage and remainder limits for that month.
14. Closed months are read-only for limits, but entries in them can still be edited (the history updates, and any rollover already applied is shown with a "changed after close" note).
15. Archiving a branch keeps it in past plans; it simply stops appearing in new ones.

## 5. Screens (MVP)

| # | Screen | Main elements |
|---|---|---|
| 1 | Home | Net total, **"This month" mini donut card** (left to spend, top 3 branches), container cards, floating "+" button, archived link |
| 2 | Container form | Name, icon/colour picker, type, start amount, description, negative toggle |
| 3 | Container detail / Log | Balance header, Purchase / Income / Transfer / Rebalance buttons, filtered log with running balance and branch tag on each row |
| 4 | Entry form | Amount keypad, title, category, **branch with live budget hint**, date, note, photo; works for purchase and income |
| 5 | Transfer form | From, to, amount, fee, date, note, optional Save branch tag |
| 6 | Rebalance | App balance, real amount input, difference, record-as options (with branch pick), rebalance history |
| 7 | **Income Plan** | "I got paid" button, income list, donut overview, day/pace line, branch cards with progress bars, Unassigned/Over chip, month switcher |
| 8 | **Branch editor** | Name, icon, kind, % / EGP toggle, value, linked container, month-end rule, alert %, live preview of the computed limit |
| 9 | **Branch detail** | Big progress visual (bar, jar or chips by kind), safe per day, pace status, list of entries tagged to this branch, 6-month history bars |
| 10 | Archive | Archived containers and branches, restore, delete |
| 11 | Settings | PIN lock, currency, rebalance reminder days, **month start day**, categories and their default branches, alerts, backup/export |

**Key user flow: logging a purchase in under 10 seconds**
Home → tap the Wallet card → Purchase → type 85 → "Food" (branch auto-set, hint shows 1,715 left) → Save.

**Key user flow: payday in under 30 seconds**
Income Plan → I got paid → 20,000 → CIB Visa → "Use template" → review the 6 branch limits → Save.

## 6. Technology Stack

| Layer | Recommended | Alternative | Trade-off |
|---|---|---|---|
| App framework | **Flutter** | React Native (Expo) | Flutter gives smoother UI and one codebase for Android and iOS; React Native is better if you already know JavaScript/React |
| Local database | **Drift (SQLite)** | Isar, expo-sqlite | Drift gives typed SQL queries and migrations, ideal for a ledger |
| State management | **Riverpod** | Bloc | Riverpod needs less boilerplate |
| Navigation | go_router | | |
| Security | local_auth + flutter_secure_storage | | Fingerprint/PIN |
| Charts (Phase 2) | fl_chart | | |
| Backup (Phase 2) | JSON export + Google Drive | Firebase / Supabase sync | Cloud sync adds accounts, servers and cost; skip it until you need multiple devices |

**Why offline-first:** your money data stays on your phone, the app works with no internet, and there are no server costs. Add cloud sync later only if you want web or multi-device access.

**Folder structure (Flutter):**
```text
lib/
  core/        (money formatting, theme, constants)
  data/        (drift database, tables, DAOs, repositories)
  features/
    containers/
    entries/
    transfers/
    rebalance/
    settings/
  shared/      (widgets: amount keypad, icon picker, container card)
```

---

## 7. Roadmap

| Phase | Duration (part-time) | Deliverables |
|---|---|---|
| **0. Design** | Week 1 | Final wireframes for the 11 screens in Figma, icon set, colour palette, branch visuals (bar, jar, chips), database schema |
| **1. Foundation** | Week 2 | Project setup, Drift database and migrations, money utilities (minor units, EGP formatting), container CRUD and archive |
| **2. Ledger** | Week 3 | Entries (purchase/income), per-container log with running balance, edit/delete with undo |
| **3. Transfers & Rebalance** | Week 4 | Transfer with fee, rebalance flow, reconciliation history, reminder badges |
| **4. Income Plan engine** | Week 5 | Branch CRUD, distribution engine (fixed → % → remainder, rounding, overage check), plan incomes, templates, category → branch mapping, unit tests on the engine |
| **5. Branch monitoring & visuals** | Week 6 | Branch tagging in forms, live budget hint, donut, progress bars with pace marker, jar and chips, safe-per-day, local alerts, month-end summary and rollover |
| **6. Polish & Safety** | Week 7 | PIN/fingerprint lock, hide balances, JSON export/import, empty states, animations |
| **7. Test & Release** | Week 8 | Full test checklist, 2 weeks of daily use across one real payday, fix bugs, release APK to your phone (or Play Store internal testing) |
| **Phase 2** | +4 weeks | Monthly reports per container, category and branch; recurring entries (rent, subscriptions auto-ticked in the Bills branch); receipt photos; search; Google Drive backup |
| **Phase 3** | Optional | Multi-currency with exchange rates, cloud sync, home-screen widget (donut + quick add), SMS parsing for Vodafone Cash / bank messages |

**Tip:** build the distribution engine as a pure function with no database or UI (input: income + branch rules; output: limits + unassigned/overage). It's the easiest part to test and the most important part to get right.

## 8. Testing Checklist

- Opening balance + 50 random entries = the expected sum (automated test).
- Deleting one side of a transfer removes both sides.
- A rebalance with difference X creates one entry of exactly X, and the new balance equals the actual amount.
- Backdated entries recalculate the running balances correctly.
- Archiving a non-zero container triggers the transfer prompt.
- Money math: 0.1 + 0.2 situations never appear, because everything is in piastres.
- The app survives being killed mid-save (database transactions roll back).
- Export → wipe → import restores identical balances.
- **Engine:** the 20,000 EGP worked example produces exactly 5,000 / 650 / 4,000 / 5,000 / 2,000 / 3,350.
- **Engine:** a salary of 20,001.37 EGP distributes every piastre (sum of limits = income, no piastre lost).
- **Engine:** branches totalling 103.75% are rejected with "Over by 750 EGP".
- **Engine:** adding a 3,000 bonus "by plan" grows only percentage and remainder branches; "single branch" grows only that branch.
- A purchase moved from Food to Fun updates both branch bars instantly.
- Visa → Wallet transfer leaves all Spend branches unchanged.
- A purchase dated on the 24th with month start day 25 counts in the previous plan.
- Rollover: 600 EGP left in Food with rule "roll over" adds +600 to next month's Food effective limit.
- Alerts fire once at 80% and once at 100%, not on every purchase after that.

## 9. Risks and How to Handle Them

| Risk | Impact | Mitigation |
|---|---|---|
| Logging feels like a chore, so you stop using the app | High | 3-tap purchase flow, quick-add button, rebalance as a safety net instead of perfect logging |
| Phone lost, so data is lost | High | Weekly backup reminder plus Google Drive export in Phase 2 |
| Balance bugs | High | The ledger design plus automated tests on every balance rule |
| Scope creep (charts, AI, sync too early) | Medium | Freeze MVP scope to sections 2.1–2.7 until you've used it daily for 2 weeks |
| Credit card logic (negative balances, statements) | Medium | MVP: treat the card as a container that's allowed to go negative; statement cycles come in Phase 3 |

---

## 10. Future Ideas (after MVP)
- **Goals inside containers**, e.g. the vault target is 50,000 EGP by June, with a progress bar fed by the Savings branch each month.
- **Recurring entries:** rent, internet, gym, created on schedule for you to confirm, and auto-ticked in the Subscriptions branch.
- **Vodafone Cash / bank SMS reading:** suggests entries from transaction SMS (Android only, needs permission), with the branch pre-filled from the category.
- **Home-screen widget:** shows the month's donut, "left to spend today" and a quick "+" button.
- **Smart plan suggestions:** after 3 months, "You always overspend Food by about 15%. Raise it to 28% and lower Fun?"
- **Insights:** "You spent 32% more on food this month than last month."

## Next Steps
1. **This week:** sketch the 8 screens on paper or in Figma. Start with Home, Container detail and Rebalance.
2. **List your real containers** (for example Wallet, Vault, Vodafone Cash, Visa) and their current amounts. These become your first test data.
3. **Decide the framework:** Flutter if you're starting fresh; React Native if you already know React.
4. **Build the database layer first** (section 3) and write the balance tests before any UI.
5. **Start using it daily from week 3,** even if it looks rough. Real use will show you what to fix before you add features.