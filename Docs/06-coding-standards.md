06: Coding Standards

Document Control

Item	Value
Product	Rasīd
Role	The concrete rules for writing, naming, testing and reviewing code
Applies to	Every Dart file in lib/ and test/, written by a human or the AI agent
Language	Dart (sound null safety), Flutter latest stable
Authority	Below docs/03-data-model.md and AGENTS.md; above architecture, design system, PRD and ticket text
Goal	Any developer or designer can open any file and understand it in under 2 minutes

How to read this file: sections 1 and 2 are the rules that matter most. The rest explains each area with a ✅ good and ❌ bad example. Section 22 lists the forbidden patterns with a search command for each, so the agent can check its own work.

1. The 12 Golden Rules

1. Money is Money. Never double, num or a bare int in domain or UI code. Raw int piastres exist only in Drift records and must be named with a Piastres suffix outside them.
2. Percent is BasisPoints. Never a double like 0.25.
3. Balances are derived. No code path writes cached_balance except the repository recompute helper, inside a transaction.
4. Multi-row writes run in one transaction. No exceptions.
5. Expected problems return Result. Throwing is only for programmer errors and storage crashes.
6. Widgets never import Drift, never call repositories and never do financial maths.
7. No raw design values in widgets. Colours, spacing, radii, durations and text styles come from AppTokens.
8. No inline user-facing strings. They live in AppStrings.
9. RTL-safe always. start/end, never left/right.
10. Time is injected. Use AppClock; pure engines take dates as parameters.
11. Every ticket ships its tests. Never weaken a correct test to get green.
12. Readable beats clever. If a reviewer has to ask "what does this do", rename it or add one line of comment explaining why.

2. Quality Bar

Area	Requirement
Static analysis	flutter analyze reports zero issues (info level included)
Formatting	dart format . produces no changes
Tests	flutter test all green
Coverage: pure engines (domain/engine, core/money)	100% lines
Coverage: repositories	90% lines or higher, including every rollback path
Coverage: controllers	80% lines or higher
Widgets	Every shared component has widget + golden tests; screens have smoke tests for empty, ready and error states
File length	Aim for under 300 lines. Over 400 lines requires a split or a one-line justification at the top of the file
Function length	Aim for under 40 lines. A build method over 60 lines must be split into private widgets
Nesting	Maximum 3 levels of if/loop nesting. Use early returns

Run coverage with: flutter test --coverage and read coverage/lcov.info (any LCOV viewer works).

3. Project Structure and Canonical Paths

The folder tree in docs/02-architecture.md section 5 is the canonical structure. Two short paths in AGENTS.md are shorthand and must be read as:

AGENTS.md shorthand	Canonical path
lib/core/money.dart	lib/core/money/money.dart
lib/core/strings.dart	lib/core/strings/app_strings.dart

The agent fixes this wording in AGENTS.md as part of ticket A0 and logs it as Doc fix #7.

3.1 Where code goes

You are writing	It goes in
A value type used everywhere (Money, Result, clock)	lib/core/
A business rule, entity, enum, command or pure calculation	lib/domain/
A Drift table, DAO, mapper or repository implementation	lib/data/
A platform wrapper (biometrics, notifications, files)	lib/application/services/
A screen, its controller and its private widgets	lib/features/<feature>/
A widget used by two or more features	lib/shared/presentation/widgets/
A route or guard	lib/navigation/
A theme token	lib/core/theme/

The "two features" rule: a widget starts private to its feature. The moment a second feature needs it, move it to shared/ in its own ticket step. Never copy it.

3.2 Feature folder shape

features/entries/
  application/
    entry_form_controller.dart     controller (Riverpod)
    entry_form_state.dart          immutable state
  presentation/
    entry_form_screen.dart         the screen
    widgets/
      branch_hint_line.dart        widgets private to this feature

4. Naming Conventions

4.1 Files and types

Thing	Convention	Example
Files	snake_case.dart, one public type per file	container_repository.dart
Classes, enums, typedefs, extensions	UpperCamelCase	MoneyContainer, EntryKind
Variables, functions, parameters	lowerCamelCase	openingAmount
Constants	lowerCamelCase (Dart style, not SCREAMING_CASE)	defaultPageSize
Private members	leading underscore	_recomputeBalance
Test files	mirror the source path + _test	test/domain/engine/distribution_engine_test.dart
Golden files	<component><state><theme>.png	app_button_pressed_dark.png

4.2 Domain words (use exactly these)

Use the glossary from AGENTS.md section 4. In particular:

• MoneyContainer for the domain entity (never Container, which collides with Flutter).
• LedgerEntry for the domain entity; EntryRecord for the Drift row.
• Branch, MonthlyPlan, PlanBranchLimit, PlanIncome, Reconciliation.
• Drift rows always end in Record: ContainerRecord, BranchRecord.
• View data for widgets ends in ViewData: ContainerSummaryViewData.

4.3 Role suffixes

Role	Suffix	Example
Repository contract	Repository	EntryRepository
Repository implementation	Drift prefix + Repository	DriftEntryRepository
DAO	Dao	EntriesDao
Controller	Controller	RebalanceController
Controller state	State	RebalanceState
Command	Command	CreateTransferCommand
Failure	Failure	InsufficientFundsFailure
Service	Service	AppLockService
Screen	Screen	PlanScreen
Bottom sheet content	Sheet	QuickActionSheet
Riverpod provider	generated: <name>Provider	entryRepositoryProvider

4.4 Booleans and money variables

• Booleans read as a yes/no question: isArchived, hasOpeningEntry, canSubmit, allowNegative. Never archived, flag, check.
• A Money variable says what the money is: availableBalance, remainingLimit, transferFee. Never amount2, val, m.
• A raw integer outside a Drift record carries its unit: amountPiastres, alertAtBp. This makes unit mistakes visible in review.

4.5 Enums

Dart enum values mirror the database text values in lowerCamelCase, with an explicit mapping:

enum EntryKind {
  opening('opening'),
  purchase('purchase'),
  income('income'),
  transferOut('transfer_out'),
  transferIn('transfer_in'),
  fee('fee'),
  adjustment('adjustment');

  const EntryKind(this.dbValue);

  /// The exact text stored in `entries.kind`. Never change an existing value.
  final String dbValue;

  static EntryKind fromDb(String value) => values.firstWhere(
        (kind) => kind.dbValue == value,
        orElse: () => throw StateError('Unknown EntryKind: $value'),
      );
}

The StateError is correct here: an unknown value in the database is a programmer or migration error, not a user error.

5. Dart Style

5.1 Formatting and imports

• dart format with default line length 80. Trailing commas on multi-line argument lists so the formatter keeps one argument per line.
• Use package imports only: import 'package:rasid/core/money/money.dart';. No relative ../../ imports.
• Import order (enforced by directives_ordering): dart:, then package:flutter, then other packages, then package:rasid. One blank line between groups.
• Never import a generated .g.dart file directly; use part.

5.2 Immutability and const

• Prefer final for locals and fields. Use var only when the value is reassigned.
• All entities, commands, states and view data are immutable: final fields, const constructors where possible, copyWith for changes.
• Use const constructors for widgets whenever the arguments allow; it avoids needless rebuilds.
• Collections in state are unmodifiable: expose List.unmodifiable(...) or IList is not used (no new dependency); just never mutate a list after putting it in state.

5.3 Types

• No dynamic. No implicit dynamic (strict analyser settings catch it).
• Always declare return types on public functions.
• Use sealed classes for closed hierarchies (failures, results, statuses with data) so switch is exhaustive and the compiler catches a missing case.
• Prefer switch expressions with patterns over if/else chains when mapping types.
• Use final class for value types that must not be extended (Money, BasisPoints, commands).

5.4 Null safety

• Never use ! on a value that comes from the user, the database or a map lookup. Handle the null.
• ! is allowed only where the type system can't see a guarantee you just checked, with that check on the previous line.
• late is allowed only for fields initialised in initState or by the framework. Never late to dodge a null check.

5.5 Functions

• One job per function. If the name needs "and", split it.
• Early return instead of nested if.
• Named parameters with required for anything with more than two parameters, or any two parameters of the same type (avoids swapped arguments like from/to).

✅ Good:

Result<void> validateTransfer({
  required MoneyContainer source,
  required MoneyContainer destination,
  required Money amount,
  required Money fee,
}) {
  if (source.id == destination.id) {
    return const FailureResult(InvalidTransferFailure.sameContainer());
  }
  if (!amount.isPositive) {
    return const FailureResult(InvalidTransferFailure.nonPositiveAmount());
  }
  if (fee.isNegative) {
    return const FailureResult(InvalidTransferFailure.negativeFee());
  }
  return const Success(null);
}

❌ Bad: positional (MoneyContainer a, MoneyContainer b, int x, int y), nested if blocks, returning bool and losing the reason.

5.6 Async

• Every Future is awaited, returned, or explicitly wrapped in unawaited(...) with a comment saying why.
• Never use async in a build method.
• After any await in a widget, check context.mounted before using context.
• Streams from Drift are consumed through providers, never subscribed manually in widgets.

6. Money and Numbers

6.1 The rules

Rule	Detail
Type	Money in domain, application and presentation. Raw int only in Drift records and mappers
Creation	Money.piastres(12550), Money.zero, Money.parse(text) (returns Result<Money>)
No doubles	There is no Money.fromDouble. Don't add one
Sign	User input is always positive. The repository applies the ledger sign (purchase becomes negative)
Percent	BasisPoints(2500). Apply with basisPoints.applyTo(money), which rounds down
Division	Only through Money helpers that state their rounding (divideFloor, allocate)
Display	Only through MoneyFormatter (inside MoneyText). Never '${x / 100} EGP'
Comparison	Money implements Comparable and ==. Never compare formatted strings

6.2 Examples

✅ Good:

final remaining = plannedLimit - usedAmount;
final safePerDay = remaining.divideFloor(remainingDays);

❌ Bad:

final remaining = (limit - used) / 100.0;        // double, unit lost
final safePerDay = (remaining / days).round();   // rounding rule hidden
Text('${remaining.toStringAsFixed(2)} EGP');     // bypasses formatter and privacy mode

6.3 The one allowed double

Rendering needs double for pixels. Convert at the last step, from basis points, inside the painter or widget:

// Allowed: progress is already computed as integer basis points.
final fillFraction = (progressBp.value.clamp(0, 10000)) / 10000;
final fillWidth = trackWidth * fillFraction;

This value is never stored, compared financially or passed back into domain code.

7. Dates and Time

• Never call DateTime.now() outside SystemAppClock. Inject AppClock through a provider.
• Pure engines receive today / now as a parameter.
• Store UTC. Convert to local only for display and for plan-period membership (local date).
• Plan periods use a LocalDate-style value (year, month, day), stored as YYYY-MM-DD text, never a DateTime at midnight.
• Format dates only through DateFormatter. Never toString() a date for the UI.
• Tests use FixedAppClock with an explicit instant. No test may depend on the real current date.

8. Errors and Result

8.1 Shape

sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);
  final AppFailure failure;
}

8.2 When to use what

Situation	Use
User can cause it (insufficient funds, duplicate name, over-allocation, invalid input)	Return FailureResult with a typed failure
Storage failed unexpectedly (disk full, locked database)	Catch at the repository edge, log without financial data, return StorageFailure
Programmer error (impossible enum, broken invariant)	Throw StateError / ArgumentError; tests must catch these
Integrity violation found in debug checks	assert / throw in debug; never in release

8.3 Failures carry data, not sentences

final class InsufficientFundsFailure extends FinancialFailure {
  const InsufficientFundsFailure({
    required this.containerName,
    required this.available,
    required this.requiredAmount,
  });

  final String containerName;
  final Money available;
  final Money requiredAmount;
}

FailureMessageMapper turns it into "Wallet only has 120.00 EGP. This purchase needs 150.00 EGP." Domain and data code never build user text.

8.4 Handling a Result

Use exhaustive switch:

final result = await repository.recordPurchase(command);
state = switch (result) {
  Success() => state.copyWith(status: FormStatus.success),
  FailureResult(:final failure) => state.copyWith(
      status: FormStatus.failure,
      failure: failure,
    ),
};

Never ignore a returned Result. The lint unused_result is enabled through the @useResult annotation on every repository method.

9. Domain Layer Rules

• Pure Dart. Allowed imports: dart:core, dart:math, dart:collection, package:meta, and other rasid/core + rasid/domain files. Nothing from Flutter, Drift, Riverpod or intl.
• Entities are immutable and validate their invariants in a named factory, not in the UI.
• Repository contracts live in domain/repositories/ and declare every method with @useResult and a doc comment that names its transaction scope:

abstract interface class TransferRepository {
  /// Creates the transfer_out, transfer_in and optional fee entries as one
  /// atomic operation. Recomputes both container balances in the same
  /// transaction. Returns [InsufficientFundsFailure] if the source cannot
  /// cover amount + fee and does not allow negative balances.
  @useResult
  Future<Result<TransferId>> create(CreateTransferCommand command);
}

• Engines (distribution_engine.dart, branch_progress.dart, running_balance_calculator.dart) are top-level pure functions or classes with no fields beyond configuration. Same input always gives the same output.

10. Data Layer Rules

10.1 Drift tables

• Column names and types match docs/03-data-model.md exactly. If they don't, the doc wins and the code is a bug.
• Use @DataClassName('XRecord') on every table.
• Booleans use BoolColumn; enums are stored as TextColumn and mapped through fromDb in mappers, not with Drift textEnum (keeps the db text stable even if Dart enum names change).
• Partial indexes and pragmas go in migration custom statements with a comment pointing to the data-model section.

10.2 DAOs

• Queries and streams only. No business rules, no Result, no formatting.
• Sums happen in SQL (SUM, COALESCE), never by loading rows into Dart.
• Every query on entries filters deleted_at IS NULL unless its name says otherwise (watchIncludingDeleted...).
• All user values go through Drift variables. String interpolation into SQL is forbidden.

10.3 Repositories: the transaction template

Business-rule failures found inside a transaction must abort it. Use a private abort signal so Drift rolls back, then convert it to a Result outside:

Future<Result<LedgerEntry>> recordPurchase(RecordPurchaseCommand command) async {
  try {
    final entry = await _db.transaction(() async {
      final container = await _containersDao.findActive(command.containerId);
      if (container == null) {
        throw _Abort(const ArchivedContainerFailure());
      }

      final balanceAfter = Money.piastres(container.cachedBalance) - command.amount;
      if (!container.allowNegative && balanceAfter.isNegative) {
        throw _Abort(InsufficientFundsFailure(
          containerName: container.name,
          available: Money.piastres(container.cachedBalance),
          requiredAmount: command.amount,
        ));
      }

      final record = _mapper.toPurchaseRecord(command, id: _ids.next(), now: _clock.nowUtc());
      await _entriesDao.insertEntry(record);
      await _recomputeBalance(container.id); // the only writer of cached_balance
      return _mapper.toDomain(record);
    });
    return Success(entry);
  } on _Abort catch (abort) {
    return FailureResult(abort.failure);
  } on Object catch (error, stackTrace) {
    _logger.error('recordPurchase failed', error, stackTrace); // no amounts or names
    return const FailureResult(StorageFailure());
  }
}

/// Thrown inside a transaction to roll it back with a typed failure.
final class _Abort implements Exception {
  const _Abort(this.failure);
  final AppFailure failure;
}

Rules shown above:
• Validation that depends on current data runs inside the transaction.
• _recomputeBalance runs the authoritative SUM and writes cached_balance. It is the only function allowed to write that column.
• The catch-all logs the operation name only.

10.4 Deferred foreign keys

For operations with circular references (plan income ↔ entry) and for backup import, the first statement inside the transaction is PRAGMA defer_foreign_keys = ON. Add a comment pointing to data-model section 9 or 19.

10.5 Migrations

• Every migration has a test that builds the old schema, inserts realistic data, migrates, and asserts balances and relations are unchanged.
• Never edit a released migration. Add a new one.
• Use Drift's schema export and schema_verifier (part of drift_dev) once version 2 exists.

11. State Management (Riverpod)

11.1 Use code generation

All providers use riverpod_annotation + riverpod_generator. Generated providers are auto-disposed by default, which is what screens want. Use @Riverpod(keepAlive: true) only for infrastructure (database, clock, repositories, services).

@Riverpod(keepAlive: true)
EntryRepository entryRepository(Ref ref) => DriftEntryRepository(
      db: ref.watch(appDatabaseProvider),
      clock: ref.watch(appClockProvider),
      ids: ref.watch(idGeneratorProvider),
    );

11.2 Controller pattern

@riverpod
class EntryFormController extends _$EntryFormController {
  @override
  EntryFormState build({required EntryDirection direction}) =>
      EntryFormState.initial(direction: direction);

  void amountChanged(Money amount) => state = state.copyWith(amount: amount);

  Future<void> save() async {
    if (!state.canSubmit) return; // also blocks double taps while submitting
    state = state.copyWith(status: FormStatus.submitting);

    final result = await ref.read(entryRepositoryProvider).recordPurchase(state.toCommand());

    state = switch (result) {
      Success() => state.copyWith(status: FormStatus.success),
      FailureResult(:final failure) =>
        state.copyWith(status: FormStatus.failure, failure: failure),
    };
  }
}

11.3 Rules

Rule	Why
ref.watch in build and providers; ref.read inside actions	Prevents rebuild loops and stale reads
Controllers never take BuildContext	Keeps them testable and free of UI
Side effects (snackbar, navigation, haptic) happen in the widget via ref.listen on a status change	One place for UI effects; controllers stay pure
State is one immutable object with an explicit status enum	No impossible flag combinations
No global "app state" controller	Each screen owns its state
Prefer streams from repositories over manual ref.invalidate	The database drives the UI

Side effect in the widget:

ref.listen(entryFormControllerProvider(direction: direction), (previous, next) {
  if (previous?.status != FormStatus.success && next.status == FormStatus.success) {
    context.pop();
  }
});

12. UI and Widget Rules

12.1 Reading tokens

Add a short accessor so every widget reads tokens the same way:

extension AppTokensX on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
}

✅ Good:

final t = context.tokens;
return Padding(
  padding: EdgeInsetsDirectional.all(t.space.md),
  child: Text(AppStrings.homeTitle, style: t.text.headingL.copyWith(color: t.color.textPrimary)),
);

❌ Bad:

return Padding(
  padding: const EdgeInsets.only(left: 16),        // raw value, not RTL-safe
  child: Text('My money', style: TextStyle(        // inline string, raw style
    fontSize: 24, color: Color(0xFFF4F4F8))),      // raw colour
);

12.2 Composition

• Screens compose shared components. If a screen needs a button, it uses AppButton. Never a raw ElevatedButton styled inline.
• Split large build methods into private widget classes (class _HeaderSection extends StatelessWidget), not helper methods that return widgets. Widget classes get their own rebuild boundary and const support.
• A widget receives ready view data and callbacks. It never reaches into providers deeper than its screen, except shared privacy and theme providers read by MoneyText.
• No logic in build beyond choosing what to show. Calculations belong in the controller or domain.

12.3 Every screen handles four states

return switch (state) {
  AsyncLoading() => const LoadingSkeleton.list(),
  AsyncError(:final error) => ErrorState.fromError(error, onRetry: retry),
  AsyncData(:final value) when value.isEmpty => EmptyState.containers(onCreate: openForm),
  AsyncData(:final value) => _ContainerList(items: value),
};

12.4 Layout

• EdgeInsetsDirectional, AlignmentDirectional, PositionedDirectional, TextAlign.start. Never left/right.
• Tap targets ≥ 48 dp (t.size.minTapTarget).
• Long lists use ListView.builder / SliverList; never a Column inside a SingleChildScrollView for unbounded data.
• Use Keys on list items that can reorder or be deleted (ValueKey(entry.id)), so animations and state follow the right row.

12.5 Motion

• Every animation duration and curve comes from t.motion, through MotionConfig.of(context), which returns reduced-motion values automatically.
• Prefer implicit animations (AnimatedContainer, AnimatedSwitcher, TweenAnimationBuilder). Use explicit AnimationController only for loops (jar wave, shimmer) and dispose it.
• Never start an animation in build.

12.6 Accessibility

• Every icon-only button has a tooltip / Semantics(label:) from AppStrings.
• Custom painters (bar, donut, jar) wrap themselves in Semantics with a text summary.
• State is never colour alone: pair with StatePill text or an icon.

13. Design-System Contract in Code

These rules keep the "change once, update everywhere" promise from docs/04-design-system.md.

13.1 Adding or changing a token

1. Add the primitive (Tier 1) if a new raw value is needed.
2. Map it in the semantic layer for all three themes (Dark, Light, Midnight Gold). A token missing in one theme fails the contract test.
3. Update lerp and copyWith in AppTokens.
4. Add a row to the design-system changelog.

13.2 Adding a shared component

Checklist:
• One file in shared/presentation/widgets/, one public widget.
• Doc comment using the template below.
• Reads tokens only; honours reduced motion; RTL-safe; semantics label.
• All applicable states from the state matrix (design system 8.3).
• Widget test + golden test in three themes.
• Added to the /_gallery screen.

13.3 Component doc comment template

/// A budget bar that shows how much of a branch limit is used, with a
/// vertical marker for where spending "should" be today.
///
/// Used on: Plan tab branch cards, Branch detail, Home "this month" card.
///
/// Props:
/// * [usedBp]  progress in basis points; values above 10000 show overflow.
/// * [paceBp]  elapsed share of the period in basis points (pace marker).
/// * [state]   visual state; drives colour and the semantics text.
///
/// States: empty, normal, attention, warning, over (striped overflow).
/// Motion: fill animates over `motion.medium`; static under reduced motion.
/// Design ref: docs/04-design-system.md section 8.2 "ProgressBarWithPace".
class ProgressBarWithPace extends StatelessWidget { ... }

13.4 Variants over copies

If a component needs a new look, add a variant parameter (AppButtonVariant.tonal) instead of creating AppTonalButton. One component, many variants, one place to change.

14. Strings and Localisation

• Every user-facing string lives in AppStrings as a static getter or function. Functions for strings with values:

abstract final class AppStrings {
  static const homeTitle = 'My money';
  static String insufficientFunds(String container, String available, String needed) =>
      '$container only has $available. This purchase needs $needed.';
}

• Pass already-formatted money strings into string functions; AppStrings never formats numbers itself.
• No string concatenation to build sentences in widgets (word order differs in Arabic).
• Phase 2 moves AppStrings to ARB files with flutter gen-l10n. Keeping every string in one class now makes that a mechanical move.
• User-entered names (containers, branches) are displayed as-is and may be Arabic; wrap them with Directionality-aware widgets, never assume LTR.

15. Logging and Privacy

• Use AppLogger only. print and debugPrint are banned by lint.
• AppLogger is a no-op in release builds except for errors without payload.
• Never log: amounts, balances, container or branch names, entry titles or notes, backup contents, PIN data.
• Allowed: operation names, record IDs (debug only), durations, error types.

✅ logger.error('transfer.create failed', error, stackTrace);
❌ logger.info('Transferred 2000 EGP from CIB Visa');

16. Comments and Documentation

16.1 What to comment

• Why, not what. Code shows what. Comments explain the reason, the rule or the trap.
• Every public class and public method in domain/, data/repositories/ and shared/ has a /// doc comment.
• Every non-obvious rule cites its source doc: // Rule: data-model 5.2 #3 (transfer integrity).

✅ Good:

// Recompute inside the transaction: the UI's balance may be stale if an entry
// was saved after the rebalance screen opened (data-model 6.2 #3).
final expected = await _entriesDao.sumForContainer(containerId);

❌ Bad:

// get the sum
final s = await dao.sum(id);

16.2 TODOs

Format: // TODO(<ticket-id>): <what and why>. Example: // TODO(E5): replace with SavingsProgress jar when built.
A TODO without a ticket ID fails review. A TODO may never be the only implementation of something the current ticket requires.

16.3 File header (only when useful)

Large or tricky files start with a 2 to 4 line summary of their responsibility and the doc sections they implement.

17. Testing Standards

17.1 Layout and naming

test/
  core/            money, formatter, result
  domain/engine/   distribution_engine_test.dart, branch_progress_test.dart
  domain/policies/
  data/            repositories and migrations, using an in-memory database
  features/        controller tests and widget tests
  shared/          component widget + golden tests
  integration/     end-to-end flows (integration_test package)
  fixtures/        builders and seed scenarios

Test names read as a sentence of behaviour:

test('purchase larger than balance in a non-negative container returns InsufficientFundsFailure', () { ... });

17.2 Structure

• Arrange, Act, Assert, separated by a blank line.
• One behaviour per test. Several expects are fine if they check one behaviour.
• Use table-driven tests for parsers and engines:

for (final (input, expectedPiastres) in [('125', 12500), ('125.5', 12550), ('0.01', 1)]) {
  test('parses "$input" as $expectedPiastres piastres', () {
    expect(Money.parse(input), Success(Money.piastres(expectedPiastres)));
  });
}

17.3 Fixtures and fakes

• Build test data with small builders in test/fixtures/ (aContainer(name: 'Wallet', openingPiastres: 100000)), never long literal constructors repeated across tests.
• Prefer hand-written fakes for repositories and the clock. Use mocktail mocks only to verify an interaction that a fake can't show.
• Repository tests use a real in-memory Drift database, not mocks of the DAO. The point is to test the SQL.
• Every repository test file ends with a check that the integrity queries (data-model section 17) return zero rows.

17.4 Golden tests

• One golden per component per state per theme, at a fixed surface size and text scale 1.0, plus one at 1.3.
• Fonts are loaded from assets in tests so goldens are stable.
• Update goldens only on purpose (flutter test --update-goldens) and mention it in the ticket report with the reason.

17.5 Forbidden in tests

• Real time (DateTime.now()), real delays (Future.delayed waiting for animations; use tester.pump(duration)), network, random values without a fixed seed.
• Changing an expected number to match buggy output.
• skip: without a ticket ID and reason.

18. Performance Standards

• Measure before optimising. Record numbers in the ticket report.
• No query inside a list item's build. Lists receive data already loaded.
• Paging: 50 items per page, loading the next page when 10 items from the end.
• CustomPainter.shouldRepaint compares inputs; never returns true unconditionally.
• Heavy work (backup serialisation, 5,000-entry fixtures) runs off the UI isolate with Isolate.run.
• RepaintBoundary around animated visuals (donut, jar, shimmer) so they don't repaint the screen.
• Release builds only for performance measurement (flutter run --profile).

19. Git and Commits

• One branch per ticket: ticket/B2-entry-repository.
• Conventional commits with the ticket ID:

feat(B2): record purchase with in-transaction balance recompute
test(B2): randomised ledger sum and rollback tests
fix(C1): delete transfer removes fee entry
docs(A0): sync theme enum and seed branches
refactor(A4): extract press feedback into shared behaviour

• Small commits that each build and pass tests.
• Never commit secrets, keystores, real backup files or personal data. .gitignore includes .jks, key.properties, .rasid-backup.json and coverage/.
• Generated files follow the policy recorded in PROGRESS.md during A1 (recommended: committed).

20. Dependencies

• Only packages listed in AGENTS.md section 5.
• Pin with caret ranges (^x.y.z) and commit pubspec.lock.
• Upgrading a package is its own ticket with tests run before and after.
• Proposing a new package requires: why, alternative, size impact, maintenance status (last release date, issue activity). The human approves before it is added.

21. Code Review Checklist

The agent runs this before writing the ticket report. The human uses it while reviewing the diff.

Correctness
• Money uses Money / BasisPoints; raw ints carry a unit suffix.
• Every multi-row write is inside one transaction; failures roll back.
• cached_balance written only by the recompute helper.
• Data-dependent validation runs inside the transaction.
• Soft-deleted entries excluded from every active query.
• Every returned Result is handled.

Architecture
• No Drift import outside data/; no Flutter import in domain/.
• Controllers have no BuildContext and no financial arithmetic.
• Time comes from AppClock or a parameter.

UI
• Tokens only; no raw colours, sizes, radii, durations or text styles.
• Shared components reused; new shared components added to the gallery.
• Strings in AppStrings; RTL-safe; semantics labels; four screen states.
• Reduced motion respected.

Quality
• Names follow section 4; no file over 400 lines without a reason.
• Comments explain why; TODOs carry a ticket ID.
• Tests added for success and failure; goldens updated only on purpose.
• dart format, flutter analyze and flutter test all clean.
• No sensitive data in logs.

22. Forbidden Patterns and How to Find Them

Run these from the project root before every ticket report. Each should return nothing (or only the listed exceptions).

Forbidden	Search command	Allowed exception
double in money code	grep -rnE "double" lib/core/money lib/domain lib/data	None
Floating literal in domain	grep -rnE "[0-9]+\.[0-9]+" lib/domain	Doc comments
DateTime.now()	grep -rn "DateTime.now()" lib	core/date/app_clock.dart
print(	grep -rnE "\bprint\(" lib	None
Raw colours	grep -rn "Color(0x" lib --include=*.dart	core/theme/tokens/
Raw durations	grep -rn "Duration(milliseconds" lib	core/theme/tokens/
Non-directional padding	grep -rnE "EdgeInsets\.(only\	fromLTRB)\	left:\	right:" lib/features lib/shared	None
Drift outside data	grep -rln "package:drift" lib/features lib/shared lib/domain	None
Flutter inside domain	grep -rln "package:flutter" lib/domain	None
Writes to cached balance	grep -rn "cachedBalance" lib/data	The recompute helper and mappers
TODO without ticket	grep -rnE "TODO[^(]" lib	None
Inline strings in widgets	grep -rnE "Text\('" lib/features lib/shared	None

On Windows without grep, run the same patterns with your IDE's project-wide regex search or Select-String in PowerShell.

23. analysis_options.yaml Baseline

include: package:flutter_lints/flutter.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  errors:
    missing_required_param: error
    missing_return: error
    unused_result: error
    must_be_immutable: error
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
    - "build/**"

linter:
  rules:
    - always_declare_return_types
    - always_use_package_imports
    - avoid_dynamic_calls
    - avoid_print
    - avoid_redundant_argument_values
    - avoid_types_as_parameter_names
    - cancel_subscriptions
    - close_sinks
    - directives_ordering
    - discarded_futures
    - prefer_const_constructors
    - prefer_const_declarations
    - prefer_final_fields
    - prefer_final_locals
    - prefer_single_quotes
    - require_trailing_commas
    - sort_child_properties_last
    - unawaited_futures
    - use_build_context_synchronously
    - use_super_parameters

If a rule creates noise that harms readability, the agent may propose disabling it in one line with a reason, logged in PROGRESS.md. It may not disable a rule silently or with // ignore: comments, except // ignore: with a ticket-ID reason for a single line.

24. Next Step

The last file is prompts/build-prompts.md: the exact prompts you paste into the agent, one per ticket, starting with Prompt 0 (orientation) and ticket A0 (doc sync), plus the engine checkpoint, the milestone review and the bug-fix prompt.