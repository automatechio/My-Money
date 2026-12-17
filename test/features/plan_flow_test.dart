// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/icons/icon_registry.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/data/repositories/drift_reconciliation_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/data/repositories/template_library.dart';
import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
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
}
