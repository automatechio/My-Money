// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/icons/icon_registry.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/appearance.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/data/repositories/drift_reconciliation_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/data/repositories/template_library.dart';
import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/entries/entry_form.dart';
import 'package:rasid/features/plans/plan_strings.dart';
import 'package:rasid/main.dart';
import 'package:rasid/navigation/app_router.dart';

import '../fixtures/test_container.dart';

typedef S = PlanStrings;
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  test(
    'template round trip, overwrite confirmation and value isolation',
    () async {
      const library = TemplateLibrary();
      const rules = [
        TemplateRule(
          'بيت',
          BranchKind.bills,
          LimitMode.fixed,
          10101,
          icon: 'bank',
          color: '#123456',
        ),
        TemplateRule('Other', BranchKind.spend, LimitMode.remainder, null),
      ];
      await library.save('My plan', rules, replace: false);
      final copy = (await library.load())['My plan']!..removeLast();
      expect(copy.single.value, 10101);
      expect((await library.load())['My plan'], hasLength(2));
      await expectLater(
        library.save('My plan', copy, replace: false),
        throwsFormatException,
      );
      await library.save('My plan', copy, replace: true);
      expect((await library.load())['My plan']!.single.name, 'بيت');
      expect((await library.load())['My plan']!.single.icon, 'bank');
      expect((await library.load())['My plan']!.single.color, '#123456');
    },
  );

  testWidgets(
    'settings creates edits and deletes independent template copies',
    (tester) async {
      tester.view.physicalSize = const Size(550, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final scope = testContainer();
      addTearDown(scope.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: scope, child: const RasidApp()),
      );
      await tester.pumpAndSettle();
      scope.read(appRouterProvider).go('/settings/plan');
      await tester.pumpAndSettle();
      Future<void> tap(String s) async {
        final target = find.text(s).last;
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap(S.personal);
      await tap(S.essentials);
      await tester.enterText(find.byType(TextField).first, 'Mine');
      await tap(S.saveTemplate);
      await tap('Mine');
      await tester.enterText(find.byType(TextField).first, 'Renamed');
      await tap(S.saveTemplate);
      await tap(S.confirm);
      expect((await const TemplateLibrary().load()).keys, ['Renamed']);
      await tester.tap(find.byTooltip('Delete template'));
      await tester.pumpAndSettle();
      await tap(S.confirm);
      expect(await const TemplateLibrary().load(), isEmpty);
      final db = scope.read(appDatabaseProvider);
      expect(await db.select(db.monthlyPlans).get(), isEmpty);
    },
  );
  testWidgets(
    'deposit below target and choose another split without losing income',
    (tester) async {
      tester.view.physicalSize = const Size(530, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final scope = testContainer();
      addTearDown(scope.dispose);
      final db = scope.read(appDatabaseProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: scope, child: const RasidApp()),
      );
      await tester.pumpAndSettle();
      await DriftContainerRepository(db).create(
        const ContainerDetails(
          name: 'Cash',
          icon: 'wallet',
          color: '#123456',
          type: ContainerType.cash,
        ),
        Money.zero,
      );
      await PlanRepository(db).create(
        db.clock.nowLocal(),
        rules: const [
          TemplateRule('Book', BranchKind.spend, LimitMode.fixed, 265000),
          TemplateRule('Savings', BranchKind.save, LimitMode.remainder, null),
        ],
      );
      final router = scope.read(appRouterProvider);
      router.go('/plan');
      await tester.pumpAndSettle();
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      final route = nav.push<bool>(
        MaterialPageRoute(
          builder: (_) => const EntryForm(
            income: true,
            initialAmount: Money.piastres(50000),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(String text) async {
        final widget = find.text(text).last;
        await tester.ensureVisible(widget);
        await tester.pumpAndSettle();
        await tester.tap(widget);
        await tester.pumpAndSettle();
      }

      await tap('Save');
      await route;
      expect((await db.select(db.containers).getSingle()).cachedBalance, 50000);
      expect(find.textContaining('2,150'), findsOneWidget);
      await tap('New split for this period');
      await tap(S.essentials);
      await tap('Apply new split');
      await tap(S.confirm);
      expect(find.text('New split for this period'), findsNothing);
      expect(await db.select(db.planIncomes).get(), hasLength(1));
      expect((await db.select(db.containers).getSingle()).cachedBalance, 50000);
    },
  );
  testWidgets(
    'legacy v2 deposit against 2650 targets explains one shortfall and rolls back',
    (tester) async {
      final scope = testContainer();
      addTearDown(scope.dispose);
      final db = scope.read(appDatabaseProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: scope, child: const RasidApp()),
      );
      await tester.pumpAndSettle();
      await DriftContainerRepository(db).create(
        const ContainerDetails(
          name: 'Cash',
          icon: 'wallet',
          color: '#123456',
          type: ContainerType.cash,
        ),
        Money.zero,
      );
      await PlanRepository(db).create(
        db.clock.nowLocal(),
        advisory: false,
        rules: const [
          TemplateRule('Book', BranchKind.spend, LimitMode.fixed, 265000),
        ],
      );
      final router = scope.read(appRouterProvider);
      router.go('/plan');
      await tester.pumpAndSettle();
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      final route = nav.push<bool>(
        MaterialPageRoute(
          builder: (_) => const EntryForm(
            income: true,
            initialAmount: Money.piastres(50000),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('2,150'), findsOneWidget);
      expect(find.textContaining('Wallet only'), findsWidgets);
      expect(find.textContaining('Income not saved'), findsOneWidget);
      nav.pop();
      await tester.pumpAndSettle();
      await route;
      await tester.tap(find.text(S.paid).first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '500');
      await tester.drag(find.byType(ListView).last, const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(S.save).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.save).last);
      await tester.pumpAndSettle();
      expect(find.textContaining('2,150'), findsOneWidget);
      expect(find.textContaining('Income not saved'), findsOneWidget);
      expect((await db.select(db.containers).getSingle()).cachedBalance, 0);
      expect(await db.select(db.planIncomes).get(), isEmpty);
    },
  );
  testWidgets(
    'choose a previous month and review an independent next-period copy',
    (tester) async {
      final container = testContainer();
      addTearDown(container.dispose);
      final db = container.read(appDatabaseProvider);
      final repo = PlanRepository(db);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const RasidApp(),
        ),
      );
      await tester.pumpAndSettle();
      final day = db.clock.nowLocal();
      final created = await repo.create(
        day,
        rules: const [
          TemplateRule(
            'My reserve',
            BranchKind.save,
            LimitMode.remainder,
            null,
            icon: 'bank',
            color: '#123456',
          ),
        ],
      );
      expect(created, isA<Success<String>>());
      final source = await db.select(db.monthlyPlans).getSingle();
      await tester.pumpAndSettle();
      container.read(appRouterProvider).go('/plan');
      await tester.pumpAndSettle();
      Future<void> tap(String label) async {
        final finder = find.text(label).last;
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(S.newPlan);
      expect(find.text(S.openExisting), findsOneWidget);
      await tap(S.nextPeriod);
      await tap(S.copyMonth);
      await tap('${source.periodStart} – ${source.periodEnd}');
      expect(find.text('My reserve'), findsOneWidget);
      await tap(S.newPlan);
      final plans = await db.select(db.monthlyPlans).get();
      expect(plans, hasLength(2));
      expect(plans, contains(source));
      final copy = plans.singleWhere((p) => p.id != source.id);
      expect((await repo.rulesFor(copy.id)).single.icon, 'bank');
      expect(await db.select(db.planIncomes).get(), isEmpty);
      expect(find.text(S.activate), findsNothing);
    },
  );
  testWidgets(
    'cancel a blank draft, customize a preset and save for another month',
    (tester) async {
      tester.view.physicalSize = const Size(400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = testContainer();
      addTearDown(container.dispose);
      final db = container.read(appDatabaseProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const RasidApp(),
        ),
      );
      await tester.pumpAndSettle();
      container.read(appRouterProvider).go('/plan');
      await tester.pumpAndSettle();
      Future<void> tap(String text) async {
        final widget = find.text(text).last;
        await tester.ensureVisible(widget);
        await tester.pumpAndSettle();
        await tester.tap(widget);
        await tester.pumpAndSettle();
      }

      await tap(S.create);
      await tap(S.blank);
      expect(find.text(S.noBranches), findsOneWidget);
      await tap(S.newBranch);
      await tester.enterText(find.byType(TextField).first, 'My test branch');
      await tester.pumpAndSettle();
      expect(find.byType(DuoIcon), findsWidgets);
      await tap(S.cancel);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(await db.select(db.monthlyPlans).get(), isEmpty);
      await tap(S.create);
      await tap(S.essentials);
      await tester.tap(find.byTooltip(S.removeLimit).first);
      await tester.pumpAndSettle();
      await tap(S.confirm);
      await tap(S.newPlan);
      final plan = await db.select(db.monthlyPlans).getSingle();
      expect(await PlanRepository(db).rulesFor(plan.id), hasLength(2));
      await tap(S.saveTemplate);
      await tester.enterText(find.byType(TextField).last, 'December');
      await tester.pump();
      await tap(S.save);
      expect((await const TemplateLibrary().load())['December'], hasLength(2));
      await DriftContainerRepository(db).create(
        const ContainerDetails(
          name: 'My wallet',
          icon: 'wallet',
          color: '#123456',
          type: ContainerType.cash,
        ),
        const Money.piastres(200000),
      );
      final wallet = await db.select(db.containers).getSingle();
      await DriftReconciliationRepository(db).reconcile(
        wallet.id,
        const Money.piastres(1200000),
        ReconciliationReason.unknown,
      );
      await tester.pumpAndSettle();
      await tap(S.paid);
      await tap(S.paidExisting);
      await tap(S.linkAction);
      await tap(S.confirm);
      expect(
        (await db.select(db.containers).getSingle()).cachedBalance,
        1200000,
      );
      expect(
        (await db.select(db.monthlyPlans).getSingle()).totalIncome,
        1000000,
      );
    },
  );
  testWidgets(
    'Arabic payday before template and branch settings on narrow phone',
    (tester) async {
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const channel = MethodChannel('rasid/updates');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async => null);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final scope = testContainer();
      addTearDown(scope.dispose);
      addTearDown(() {
        Language.arabic = false;
        Language.eastern = false;
      });
      final db = scope.read(appDatabaseProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: scope, child: const RasidApp()),
      );
      await tester.pumpAndSettle();
      await scope.read(appearanceProvider.notifier).update(arabic: true);
      await DriftContainerRepository(db).create(
        const ContainerDetails(
          name: 'البنك',
          icon: 'bank',
          color: '#123456',
          type: ContainerType.cash,
        ),
        Money.zero,
      );
      final router = scope.read(appRouterProvider);
      router.go('/plan');
      await tester.pumpAndSettle();
      Future<void> tap(String label) async {
        for (var i = 0; i < 8 && find.text(label.tr).evaluate().isEmpty; i++) {
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -240),
          );
          await tester.pumpAndSettle();
        }
        final finder = find.text(label.tr).last;
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(S.create);
      await tap(S.paid);
      await tester.enterText(find.byType(TextField).first, '٨٠٠٠');
      await tester.pumpAndSettle();
      await tap(S.chooseStart);
      expect(await db.select(db.planIncomes).get(), isEmpty);
      await tap(S.essentials);
      await tap(S.newPlan);
      expect(
        (await db.select(db.monthlyPlans).getSingle()).totalIncome,
        800000,
      );
      expect(
        (await db.select(db.containers).getSingle()).cachedBalance,
        800000,
      );
      router.go('/plan');
      await tester.pumpAndSettle();
      expect(find.text('Monthly summary'.tr), findsOneWidget);
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      final done = nav.push<bool>(
        MaterialPageRoute(
          builder: (_) => const EntryForm(
            income: true,
            initialAmount: Money.piastres(100000),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Additional income'.tr), findsOneWidget);
      await tap('Save');
      expect(nav.canPop(), isFalse);
      expect(await done, isTrue);
      expect(
        (await db.select(db.monthlyPlans).getSingle()).totalIncome,
        900000,
      );
      expect(
        (await db.select(db.containers).getSingle()).cachedBalance,
        900000,
      );
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      await tap(S.needs);
      await tap('Branch settings');
      expect(find.byType(TextField), findsWidgets);
      expect(tester.takeException(), isNull);
      await scope.read(appearanceProvider.notifier).update(arabic: false);
      await tester.pumpAndSettle();
    },
  );
}
