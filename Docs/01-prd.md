01: Product Requirements Document

Document Control

Item	Value
Product	Rasīd
Status	MVP definition
Primary platform	Android
Default currency	Egyptian pound, displayed as EGP
Primary market	Egypt
Product type	Offline-first personal money manager
Target user	One person managing their own money
Data model	Ledger-based
Navigation	Home, Plan, Activity, Settings
Source of schema truth	docs/03-data-model.md
Source of implementation progress	docs/PROGRESS.md

Working-name rule: “Rasīd” is a working name. It must be defined in one configuration location and must not be hard-coded throughout the application.

1. Product Summary

Rasīd is a private money-management application that models where a user’s money exists in real life.

The user creates virtual containers representing places such as:

• Physical wallet
• Home vault
• Vodafone Cash
• Bank account
• Debit card
• Credit card
• Savings account

Each container has its own balance and transaction log. Instead of allowing the user to overwrite a balance, every change is recorded as a ledger entry. This keeps the history explainable and allows the application to reconcile its records with reality through a rebalance process.

The application also includes a monthly Income Plan. When income arrives, the user selects the container receiving it and distributes the income across named branches, such as Savings, Food, Transport, Subscriptions and Entertainment. A branch may use a fixed amount, a percentage of income or the remaining unassigned amount.

Purchases are connected to both:

1. A container, describing where the money came from
2. A branch, describing what the money was intended for

The application then monitors each branch using progress indicators, spending pace and a safe-to-spend-per-day calculation.

2. Product Vision

Create a money application that is:

1. Accurate enough to trust
2. Fast enough to use after every purchase
3. Private enough for personal financial data
4. Simple enough to understand without accounting knowledge
5. Smart enough to guide decisions without taking control away from the user

The application should feel like a reliable representation of the user’s real money, not merely an expense tracker.

3. Product Principles

3.1 Reality comes first

The application must represent money as it exists in real life. If the application says a wallet contains 1,240 EGP while the user counts 1,190 EGP, the application must provide a clear process for explaining and recording the 50 EGP difference.

3.2 Every balance must be explainable

A balance must always be traceable to:

• The opening amount
• Income entries
• Purchase entries
• Transfer entries
• Fees
• Rebalance adjustments

The application must never silently change a balance.

3.3 Speed is part of the product

The user is unlikely to maintain accurate data if recording a purchase is slow. Frequent actions must therefore require minimal navigation and input.

The target purchase flow is:

1. Tap the global add button
2. Select Purchase
3. Enter the amount
4. Confirm or adjust the suggested container and branch
5. Save

When defaults are correct, the flow should take less than 10 seconds.

3.4 Containers and branches must remain separate

A container answers:

Where is this money physically or digitally located?

A branch answers:

What is this money intended for?

Moving 2,000 EGP from a Visa container to a Wallet container changes the money’s location but does not represent spending. It must not consume a spending branch.

3.5 Smart defaults, not forced automation

The application should suggest:

• The most recently used container
• A branch based on the selected category
• A title based on previous similar entries
• A monthly plan based on the previous template

The user must always be able to review and change these suggestions before saving.

3.6 Offline by default

Core features must work without internet access, user accounts or cloud services. Financial data remains on the device unless the user explicitly exports it.

4. Product Goals

4.1 MVP goals

The MVP must allow the user to:

1. Create and manage containers representing real money locations.
2. See the current balance of every active container.
3. Record purchases, income, fees and adjustments.
4. Transfer money between containers without counting the transfer as spending.
5. compare a container’s application balance with its real balance.
6. Record and explain balance differences through rebalance.
7. Record monthly income in the container that received it.
8. Distribute monthly income across configurable branches.
9. Monitor spending, saving, bills and debt branches.
10. Review all activity across all containers.
11. Protect the application with a local lock.
12. Export and restore a local backup.

4.2 Quality goals

Goal	Target
Purchase entry speed	Less than 10 seconds with defaults
Purchase save response	UI updated in under 100 ms after database completion
Balance correctness	Derived ledger sum always matches displayed balance
Offline support	All MVP features work in airplane mode
Navigation depth	Major areas accessible in one tab tap
Core navigation tabs	Exactly four
Data recovery	Export and import restore equivalent financial records
Accessibility	Minimum 48 dp interactive targets
Entry history scale	Responsive with at least 5,000 entries

5. Non-Goals for the MVP

The following features must not be included in the first release:

• User registration or sign-in
• Cloud database or automatic cloud synchronisation
• Shared family accounts
• Web dashboard
• Bank API connections
• Automatic Vodafone Cash integration
• SMS transaction parsing
• Currency conversion
• Investment portfolio tracking
• Loan amortisation calculations
• Receipt scanning or OCR
• AI financial advice
• Automatic recurring-entry creation
• Google Drive automatic backup
• Advanced analytics dashboards
• Home-screen widgets
• Complex credit-card statement management
• Automatic transaction categorisation using remote services

These may be considered after the MVP has been used through at least one complete income cycle.

6. Target User

6.1 Primary user

An individual who receives monthly or irregular income and stores money across several locations, such as cash, Vodafone Cash, a bank card and savings at home.

The user wants to know:

• How much money exists in each location
• How much money exists in total
• Where recent spending went
• How much remains for each monthly purpose
• Whether the application still matches reality
• Whether savings and bill targets are on schedule

6.2 User characteristics

The MVP assumes the user:

• Manages only their own finances
• Uses one primary mobile device
• Enters transactions manually
• Primarily uses EGP
• May sometimes forget to record purchases
• Wants control over their budget structure
• Does not need formal accounting terminology
• Values speed and privacy over extensive automation

7. Core Jobs to Be Done

Job 1: Know where my money is

When my money is split across cash, Vodafone Cash, cards and savings, I want to see each amount separately and the combined total so I know what I actually have.

Job 2: Record money movement quickly

When I spend or receive money, I want to record it in seconds so the application remains accurate without becoming a chore.

Job 3: Correct the application when reality differs

When I count my cash or check an account, I want to compare it with the application and record any difference so the balance becomes correct without losing history.

Job 4: Decide how monthly income should be used

When I receive income, I want to divide it into savings, spending, bills and other purposes so every part of the income has a job.

Job 5: Know whether I am overspending

During the month, I want to see how much each branch has used, how much remains and whether my spending pace is safe.

Job 6: Understand past activity

When I need to investigate a balance or purchase, I want to search and filter my activity so I can find the relevant entry.

8. Information Architecture

The application uses exactly four persistent bottom-navigation tabs.

Tab	Primary responsibility
Home	Net worth, containers, balances, current-month summary and container access
Plan	Monthly income, branch limits, progress and month-end actions
Activity	Combined entry history across all containers, with search and filtering
Settings	Security, preferences, categories, branch mappings and backup

A global floating add button appears on Home, Plan and Activity. It opens actions for:

• Purchase
• Income
• Transfer

The following are pushed screens or modal flows, not tabs:

• Container details
• Container editor
• Entry editor
• Transfer form
• Rebalance
• Branch details
• Branch editor
• Monthly plan setup
• Archived containers
• Backup and restore

9. Core Domain Concepts

Concept	Meaning
Container	A real location in which money exists
Entry	A signed movement of money in one container
Purchase	A negative entry representing spending
Income	A positive entry representing received money
Transfer	Linked entries moving money between two containers
Fee	A negative entry associated with a service or transfer
Rebalance	Comparing the application balance with the real balance
Reconciliation	The saved record of a rebalance event
Adjustment	An entry created to resolve a balance difference
Branch	A reusable monthly budget purpose
Monthly plan	One period’s income and branch-limit snapshot
Plan income	Income connected to a monthly plan
Unplanned spending	An expense not assigned to a branch
Plan period	The date range controlled by the configured monthly start day

10. Functional Requirements

10.1 Container Management

Purpose

Containers represent the real places where money is stored.

Required container types

• Cash
• Bank account
• Card
• Mobile wallet
• Savings
• Other

The type is descriptive. Behaviour such as allowing a negative balance is controlled separately.

Container fields

Field	Requirement
Name	Required, maximum 30 characters
Icon	Required, selected from the built-in icon set
Colour	Required, selected from the application palette
Type	Required
Opening amount	Required; may be zero
Currency	Defaults to EGP
Description	Optional, maximum 200 characters
Allow negative	Defaults to false
Include in net worth	Defaults to true
Sort order	Controlled by drag-and-drop
Archived state	Defaults to false

Creation behaviour

Creating a container must atomically create:

1. The container
2. Exactly one opening entry

The opening amount may be positive, zero or negative when negative balances are allowed.

Editing behaviour

The user may edit:

• Name
• Icon
• Colour
• Type
• Description
• Negative-balance setting
• Net-worth inclusion

Changing the original opening amount must edit the opening entry. The interface must warn that this changes all later running balances.

Archive behaviour

Archiving removes the container from the normal Home list and prevents new activity.

If its balance is not zero, the application must offer:

• Transfer the balance to another container
• Archive while retaining the balance
• Cancel

An archived container:

• Keeps all history
• Is excluded from active-container selection
• Cannot send or receive new entries
• Can be restored
• Remains visible in historical activity

Permanent deletion is not required in the initial MVP release. This reduces the risk of accidental financial-data loss.

Acceptance criteria

• Creating a container with 1,000 EGP produces a 100,000-piastre opening entry.
• The displayed balance is 1,000.00 EGP.
• Editing metadata does not alter the balance.
• Archiving does not delete entries.
• Restoring returns the container to active lists.
• Active container names must be unique without case sensitivity.

10.2 Container Detail and Log

Purpose

The container detail screen explains the container’s complete balance.

Header content

• Container icon and name
• Current balance
• Currency
• Last activity date
• Last rebalance date
• Rebalance-due indicator
• Purchase, Income, Transfer and Rebalance actions

Log behaviour

Entries must be:

• Ordered by occurrence date, newest first
• Grouped by day
• Displayed with title, category, branch, amount and type
• Accompanied by the running balance after that entry
• Searchable by title and note
• Filterable by entry kind, category and date range

The running balance must be calculated in chronological order. A backdated entry must therefore update later running balances.

Entry actions

The user may:

• View details
• Edit eligible entries
• Soft-delete an entry
• Undo deletion for five seconds

Transfer entries must not be edited or deleted independently. The application must open the linked transfer operation.

Acceptance criteria

• The latest displayed balance matches the ledger sum.
• A backdated purchase updates every later running balance.
• Soft-deleted entries disappear from normal logs and balance calculations.
• Undo restores the entry and balance.
• Searching does not modify the underlying data.

10.3 Purchase and Income Entry

Purchase flow

Required fields:

• Amount
• Container
• Title

Optional or defaulted fields:

• Category
• Branch
• Occurrence date and time
• Note

The numeric amount input must receive focus immediately.

A purchase amount is entered as a positive human-readable number but stored as a negative integer amount.

Income flow

Required fields:

• Amount
• Destination container
• Title

Income is stored as a positive integer amount.

The user may choose whether the income should:

• Remain ordinary income
• Be added to the active monthly plan
• Be assigned entirely to one branch

Smart defaults

The application may suggest:

• The last-used active container
• A branch based on category-to-branch mapping
• The current date and time
• A previously used title associated with the category

Suggestions must remain editable.

Live branch feedback

When a purchase has a branch, the form must show:

• Current branch remaining amount
• Remaining amount after the proposed purchase
• A warning when the branch would exceed its alert threshold
• An over-limit warning when the branch would be exceeded

Overspending a branch is allowed after a clear warning. A budget is guidance, not a hard limit.

Negative-container protection

If a purchase would make the container balance negative and the container does not permit negative balances:

• Saving must be blocked.
• The exact available amount must be shown.
• The user may edit the amount, choose another container or cancel.

The application must not offer an unrestricted “save anyway” action because that would violate the container rule.

Acceptance criteria

• 85 EGP is stored as -8500.
• 20,000 EGP income is stored as 2000000.
• Changing the category updates the suggested branch.
• A branch may be cleared, producing Unplanned spending.
• Saving updates the container balance and branch progress immediately.
• No floating-point type is used.

10.4 Transfers

Purpose

A transfer changes where money is stored without counting it as spending.

Required fields

• Source container
• Destination container
• Amount
• Date and time

Optional fields:

• Fee
• Note
• Save-branch connection when the destination represents savings

Ledger behaviour

A transfer of 2,000 EGP from Visa to Wallet creates:

• Visa transfer_out: -200000
• Wallet transfer_in: +200000

A 10 EGP fee additionally creates:

• Visa fee: -1000

All entries share the operation context required to update or delete them atomically.

Rules

• Source and destination must differ.
• Both containers must be active.
• Amount must be greater than zero.
• Fee cannot be negative.
• Source funds must be sufficient unless negative balances are allowed.
• Editing updates every linked entry.
• Deleting soft-deletes every linked entry.
• Ordinary transfers must not affect Spend, Bills or Debt branch usage.
• A transfer into a linked savings container may fund a Save branch when explicitly tagged.

Acceptance criteria

• The total across the two containers changes only by the transfer fee.
• Spend branches remain unchanged.
• Failure to create any side of the transfer rolls back the entire operation.
• Editing the amount keeps both sides equal and opposite.

10.5 Rebalance and Reconciliation

Purpose

Rebalance aligns a container’s application balance with its real-world amount while preserving an explanation.

Flow

1. Display the current application balance.
2. Ask for the real amount.
3. Calculate difference = real amount - application balance.
4. Display the signed difference.
5. Let the user record the result.

Difference options

If the difference is not zero:

• Record as forgotten purchase
• Record as bank or wallet fee
• Record as interest or cashback
• Record as lost or found money
• Record as unknown adjustment

If “forgotten purchase” is selected, the flow may collect:

• Purchase title
• Category
• Branch
• Note

For other reasons, an adjustment entry is created.

If the difference is zero, save a successful checked reconciliation without a money entry.

Reconciliation record

The saved record must include:

• Container
• Expected balance
• Actual balance
• Difference
• Reason
• Optional note
• Date and time

Reminder

A container is considered due for rebalance when:

• It has never been rebalanced, or
• Its most recent rebalance exceeds the configured reminder interval

The default interval is 14 days.

Acceptance criteria

If the application balance is 1,240 EGP and the real amount is 1,190 EGP:

• Difference is -5000 piastres.
• One adjustment or forgotten-purchase entry is created.
• The resulting balance is exactly 1,190 EGP.
• A reconciliation record retains the expected and actual values.
• The operation is atomic.

10.6 Monthly Income Plan

Purpose

The Income Plan gives each month’s income a defined purpose and monitors actual activity against it.

Plan period

The period begins on the configured month_start_day.

For MVP safety, the selectable start day is 1 through 28. This avoids ambiguous behaviour in shorter months.

Examples:

• Start day 1: 1 December through 31 December
• Start day 25: 25 November through 24 December

Only one plan may exist for a given period.

Adding plan income

The user chooses:

• Income amount
• Receiving container
• Income title
• Date
• Distribution method

Distribution methods:

1. By plan: increases total plan income and recalculates percentage and remainder limits.
2. Single branch: allocates the added income to one selected branch without proportionally increasing every branch.

Adding plan income must also create a real income entry in the selected container.

Plan statuses

• Draft: being configured and not yet used for monitoring
• Active: current working plan
• Closed: period completed and month-end actions confirmed

Template behaviour

The application maintains reusable branch definitions. Starting a new period may copy:

• Branch order
• Branch kinds
• Limit modes
• Limit values
• Linked containers
• Alert thresholds
• Month-end rules

Each period stores its own snapshot. Editing a branch in a later period must not rewrite old plans.

10.7 Branches

Branch types

Kind	Purpose	Progress meaning
Spend	Flexible purchases	Amount spent against limit
Save	Saving target	Amount transferred or marked as funded
Bills	Required bills and subscriptions	Amount paid against limit
Debt	Debt repayment target	Amount paid against target

Limit modes

Fixed

The branch receives an exact money amount.

Example:

• Rent: 5,000 EGP

Percentage

The branch receives a percentage of total plan income.

Example:

• Savings: 20% of 20,000 EGP = 4,000 EGP

Percentages are always based on total plan income, not on the amount remaining after fixed branches.

Remainder

The branch receives all money left after fixed and percentage branches.

Only one remainder branch is permitted in a plan.

Branch fields

• Name
• Icon
• Colour
• Kind
• Limit mode
• Limit value
• Optional linked container
• Month-end rule
• Alert threshold
• Sort order
• Archived state

Distribution order

The engine must:

1. Calculate every fixed branch.
2. Calculate every percentage branch from total plan income.
3. Sum fixed and percentage results.
4. Detect whether the result exceeds income.
5. Assign the remaining amount to the remainder branch when one exists.
6. Otherwise display the amount as unassigned.
7. Allocate rounding residue according to the data-model rules.

Over-allocation

If fixed and percentage allocations exceed income:

• The plan cannot be activated.
• The application must show the exact overage.
• The branches causing the allocation must remain editable.
• No silent scaling or proportional reduction is allowed.

Under-allocation

If allocation is below total income and no remainder branch exists:

• The plan may remain a draft.
• The unassigned amount must be clearly visible.
• Activation requires either assigning the remaining amount or confirming that it will remain unplanned.

Required engine example

Total income: 20,000 EGP

Branch	Mode	Rule	Result
Rent	Fixed	5,000 EGP	5,000 EGP
Subscriptions	Fixed	650 EGP	650 EGP
Savings	Percentage	20%	4,000 EGP
Food	Percentage	25%	5,000 EGP
Transport	Percentage	10%	2,000 EGP
Fun	Remainder	Remaining amount	3,350 EGP
Total			20,000 EGP

This result must be covered by an automated test.

10.8 Branch Monitoring

Spend branches

Used amount equals qualifying purchases, fees and relevant adjustments assigned to the branch during the plan period, reduced by refunds assigned to the same branch.

Save branches

Progress is based on qualifying funding activity, normally transfers into the linked savings container that are explicitly assigned to the Save branch.

Merely increasing a linked container’s balance through unrelated income must not automatically count as branch funding.

Bills branches

MVP monitoring is amount-based:

• Paid amount
• Limit
• Remaining amount
• Progress state

A detailed recurring subscription checklist is reserved for a later phase.

Debt branches

Progress measures confirmed debt payments assigned to the branch. Internal transfers count only when explicitly identified as debt payment activity.

Unplanned spending

Entries with no branch must be shown separately as Unplanned.

Unplanned spending:

• Affects the container balance and total spending
• Does not consume an existing branch
• Appears prominently on the Plan screen
• Can be reassigned by editing the entry

Progress states

Condition	State
Below 70% of limit	Normal
70% up to alert threshold	Attention
Alert threshold up to 100%	Warning
Above 100%	Overspent
Limit is zero with usage above zero	Overspent
No activity	Empty

The branch’s configured alert threshold defaults to 80%. Visual presentation may begin changing before the notification threshold.

Spending pace

The pace marker represents the portion of the plan period that has elapsed.

The application compares:

• Percentage of limit used
• Percentage of period elapsed

This is guidance, not a prediction.

Safe to spend per day

For applicable spending branches:

remaining amount ÷ remaining calendar days

Rules:

• Integer division rounds down to whole piastres.
• The current day is included only according to the precise formula documented in the domain-engine specification.
• After the period ends, safe-to-spend is zero.
• When the branch is overspent, safe-to-spend is zero.

10.9 Home Screen

Required content

• Total net worth across active included containers
• Hide/show balance action
• Active container cards
• Current-plan summary
• Global add button
• Link to archived containers

Container card content

• Icon
• Name
• Current balance
• Most recent activity
• Rebalance-due indicator
• Type or short description when useful

Net-worth rules

• Only active containers with include_in_total = true are included.
• Each currency is totalled separately.
• No currency conversion occurs.
• Negative card balances reduce the total when included.
• Hidden balances display obscured values throughout the application.

Current-plan summary

The Home screen uses a compact summary rather than the full planning interface. It shows:

• Remaining planned amount
• Period progress
• Up to three branches needing attention
• A direct action to open the Plan tab

10.10 Plan Screen

Required content

• Current period selector
• Total plan income
• Total remaining
• Unassigned amount
• Unplanned spending
• Plan progress visual
• Branch cards
• Add-income action
• Add/edit branch action
• Month-end state when applicable

Branch card content

• Branch icon and colour
• Branch name
• Used or funded amount
• Effective limit
• Progress indicator
• Pace indicator where applicable
• Remaining amount
• Safe-to-spend value where applicable
• Clear state such as On track, Watch pace or Overspent

The interface must not rely only on colour. Each state needs a text label or icon.

10.11 Activity Screen

Purpose

Activity provides one searchable log across all containers.

Required filters

• Entry kind
• Container
• Branch
• Category
• Date range
• Amount direction

Required display

Each row includes:

• Entry title
• Container
• Branch or Unplanned
• Occurrence date
• Signed amount
• Entry-kind indicator

Transfer rows should make the direction understandable without presenting them as purchases.

Search

Search covers:

• Title
• Note
• Container name
• Category name
• Branch name

The implementation must remain responsive with at least 5,000 entries by querying and paging rather than loading the entire ledger into memory.

10.12 Settings

Required settings groups

General

• Default currency
• Monthly plan start day
• Rebalance reminder interval
• Theme preference

Organisation

• Categories
• Category-to-branch defaults
• Archived containers
• Archived branches

Privacy and security

• Application lock
• Biometric unlock where available
• Hide balances

Data

• Export backup
• Import backup
• Backup information and warning

Backup requirements

An export must include all application records required to restore:

• Containers
• Entries
• Reconciliations
• Categories
• Branches
• Plans
• Plan limits
• Plan-income links
• Settings

Import must validate the file before modifying existing data.

The restore operation must be atomic. If validation or import fails, the existing database must remain unchanged.

11. Notifications

All MVP notifications are local.

Supported notification types:

• Branch reaches its alert threshold
• Branch first exceeds 100%
• Rebalance reminder
• Optional payday reminder
• Approaching plan end
• Unassigned money near period end

Notification rules

• An alert-threshold notification fires once per branch per plan.
• An overspending notification fires once when the branch first crosses 100%.
• Editing an old entry must not repeatedly trigger historical notifications.
• Notifications must never expose financial amounts on the lock screen when privacy mode is enabled.
• The user can disable each notification category.

12. Security and Privacy Requirements

• Core data remains on the device.
• No analytics or remote tracking is included in the MVP.
• No money amount, note or container name is written to release logs.
• The application supports PIN and biometric protection.
• Biometric access is an unlock method, not the only recovery mechanism.
• Sensitive lock configuration is stored using secure device storage.
• Exported backup files are sensitive. Before export, the application must warn the user to store the file privately.
• Backup encryption is desirable but not required for the first internal MVP. Unencrypted exports must be clearly labelled.

13. Accessibility and Localisation

Accessibility

• Minimum interactive target: 48 dp
• Text must respect system font scaling
• Financial state must not be communicated by colour alone
• Buttons and icons require semantic labels
• Charts require textual summaries
• Confirmation errors must explain how to correct the problem
• Motion should respect reduced-motion preferences where supported

Localisation readiness

English is the first MVP language, but layouts must be Arabic-ready.

Requirements:

• Use directional rather than left/right layout values.
• Keep user-facing strings centralised.
• Do not embed words inside visual assets.
• Money and dates must use locale-aware formatters.
• Container and branch names entered by the user may contain Arabic or English.
• Search should handle both scripts without crashing or corrupting text.

14. Empty, Loading and Error States

Every major screen must define all three states.

Empty examples

• Home with no containers: explain containers and show “Create your first container.”
• Activity with no entries: explain that purchases and income will appear here.
• Plan with no active plan: show “Create this month’s plan.”
• Branch with no activity: show the full target and a direct add action.

Loading

Most core data is local, so loading indicators should be short and restrained. Avoid full-screen loading states when existing cached UI can remain visible.

Errors

Errors must be actionable and specific.

Good:

Wallet has 120.00 EGP. This purchase requires 150.00 EGP.

Bad:

Something went wrong.

Expected business errors must not be presented as crashes.

15. Critical Edge Cases

Situation	Required behaviour
Purchase equals exact container balance	Allow; resulting balance is zero
Purchase exceeds non-negative container	Block with exact shortfall
Backdated purchase	Recalculate later running balances and affected plan
Transfer source equals destination	Block
Transfer fee causes insufficient funds	Block entire transfer
Rebalance difference is zero	Save checked reconciliation; no adjustment entry
Plan income is deleted	Recalculate total income and branch limits
Percentage branches exceed 100%	Detect exact monetary overage
Fixed branches exceed income	Block plan activation
No remainder branch	Show unassigned amount
More than one remainder branch	Block save
Branch archived	Keep it in historical plans; exclude from new templates
Container archived	Keep historical entries; block new activity
Entry moved to another branch	Update both branch totals immediately
Entry moved across plan periods	Update both plans
Month start day changed	Existing plan periods remain historical snapshots; new periods use the new setting
Device time changes	Stored occurrence timestamps remain stable
Import file is damaged	Abort import without changing current data
Duplicate active container name	Block with clear name error
Negative credit-card balance	Allowed only when container permits negative values
Refund exceeds branch spending	Branch used amount may become negative; show it as net credit rather than corrupting progress

16. Success Metrics

The MVP does not include analytics. Success will be evaluated manually during internal use.

Product validation period

Use the application daily for:

• At least 30 consecutive days
• At least one complete income-plan period
• At least one payday
• At least 100 recorded entries
• At least four active containers
• At least one rebalance per container

Validation targets

Metric	Target
Purchases entered on the same day	At least 90%
Median purchase-entry time	Under 10 seconds
Unexplained balance differences after rebalance	Zero
App crashes causing data loss	Zero
Incorrect transfer totals	Zero
Incorrect distribution-engine results	Zero
Days the app is opened during test period	At least 25 of 30
Backup and restore drill	One successful full restore

Qualitative validation questions

At the end of the period:

1. Did the application consistently match reality after rebalance?
2. Was adding a purchase fast enough to continue using daily?
3. Were branches understandable without reading instructions?
4. Did pace and safe-to-spend information affect decisions?
5. Were any tabs difficult to find or unnecessary?
6. Which manual steps felt repetitive?
7. Did any notification become annoying?
8. Was the monthly plan useful enough to repeat next month?

17. MVP Release Acceptance Criteria

The MVP is ready for internal daily use only when all conditions below are met.

Ledger integrity

• Every container has exactly one opening entry.
• All displayed balances match their active-entry sums.
• Editing and soft-deleting entries updates balances correctly.
• Backdated entries produce correct running balances.
• No money calculation uses floating-point values.

Transfers

• Both sides and any fee are created atomically.
• Editing updates the complete transfer.
• Deleting removes the complete transfer from active calculations.
• Ordinary transfers do not affect spending branches.

Rebalance

• The exact difference is calculated and shown.
• Non-zero differences create the correct signed entry.
• Zero differences create no money entry.
• Reconciliation history remains available.

Monthly plan

• Fixed, percentage and remainder modes produce exact results.
• The 20,000 EGP golden example passes.
• Every piastre is accounted for when a remainder branch exists.
• Over-allocation is blocked with an exact error.
• Purchases update branch progress immediately.
• Historical plans remain stable when templates change.

Safety

• Application lock works after restart.
• Hide-balances mode covers all major balance surfaces.
• Export produces a valid backup.
• Import restores equivalent balances and relationships.
• Failed import leaves the current database unchanged.

Product quality

• Four-tab navigation works consistently.
• The global add button is available on Home, Plan and Activity.
• Empty states include a clear next action.
• Interactive targets meet the minimum size.
• Light and dark themes are usable.
• Core screens support RTL-safe layout.
• Static analysis and the complete automated test suite pass.

18. Delivery Priorities

Development must follow this order:

1. Foundation: application shell, money type and database
2. Containers and ledger: reliable balance foundation
3. Transfers and rebalance: reality-matching tools
4. Income Plan engine: pure and heavily tested distribution logic
5. Branch monitoring: progress and guidance
6. Security and backup: protection before daily use
7. Polish: motion, empty states and visual refinement

Visual polish must not be used to postpone balance correctness, migration safety or tests.

19. Risks and Product Responses

Risk	Impact	Product response
Manual logging becomes tiring	User stops maintaining accurate data	Fast add flow, remembered defaults and rebalance safety net
A balance calculation is wrong	Trust in the entire application is lost	Ledger source of truth, integer money and automated invariant tests
Too many screens slow navigation	Frequent actions feel difficult	Four tabs and one global add button
Budget setup is too complex	User avoids planning	Template reuse, clear modes and live amount previews
Over-automation makes incorrect assumptions	User loses control	Suggestions remain editable and visible
Device is lost	Financial history is lost	Local export and backup reminders
Backup import damages current data	Severe data loss	Validate first and import atomically
Scope expands before core use	MVP takes too long and remains untested	Explicit non-goals and ordered milestones
Credit-card behaviour is misunderstood	Net worth becomes confusing	Per-container negative setting and net-worth inclusion control
Notifications become noisy	User disables all notifications	One threshold alert and one overspend alert per branch and period

20. Product Decisions

The following decisions are fixed for the MVP:

1. The application uses four bottom tabs.
2. Containers and branches are separate concepts.
3. Balances come from a ledger, never direct editing.
4. Money is stored as integer piastres.
5. Percentage limits use total plan income.
6. Only one remainder branch is allowed per plan.
7. Budget limits warn but do not block spending.
8. Non-negative container rules do block spending.
9. Transfers do not count as spending.
10. Historical monthly plans use snapshots.
11. Existing plan periods do not change when the monthly start-day setting changes.
12. Container permanent deletion is postponed until a safe archival and backup flow has been validated.
13. Bills monitoring is amount-based in the MVP; recurring subscription checklists come later.
14. The MVP works without accounts, internet or remote services.
15. Correctness takes priority over speed, and speed takes priority over decorative features.

21. Next Step

Use this PRD to define the technical boundaries in docs/02-architecture.md. The architecture must preserve the ledger rules, integer-money rules, atomic operations, offline operation and four-tab navigation defined here.