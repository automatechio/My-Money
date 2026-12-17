// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/strings/ledger_strings.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/entries/entry_controller.dart';
import 'package:rasid/features/plans/plan_commands.dart';
import 'package:rasid/features/plans/plan_strings.dart';
import 'package:rasid/main.dart';
import 'package:rasid/navigation/app_router.dart';

import '../fixtures/test_container.dart';

void main() {
  test('manual branch and explicit None survive category changes, stale suggestions cannot leak', () {
    String? choose(String? branch, String? suggested, {bool manual = true}) =>
        resolveBranch(
          branch: branch,
          manual: manual,
          initial: null,
          suggestion: suggested,
          available: ['food', 'family'],
        );
    expect(choose(null, 'food', manual: false), 'food');
    expect(choose('family', 'food'), 'family');
    expect(choose(null, 'food'), isNull);
    expect(choose(null, 'archived', manual: false), isNull);
    expect(choose('old', 'food'), 'food');
  });
  testWidgets(
    'container actions, clear search and category unmapping on a small display',
    (tester) async {
      tester.view.physicalSize = const Size(340, 790);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = testContainer();
      addTearDown(container.dispose);
      final db = container.read(appDatabaseProvider);
      await DriftContainerRepository(db).create(
        const ContainerDetails(
          name: 'حساب CIB الشخصي',
          icon: 'wallet',
          color: '#123456',
          type: ContainerType.cash,
        ),
        const Money.piastres(200000),
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const RasidApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('حساب CIB الشخصي'));
      await tester.pumpAndSettle();
      expect(find.text(LedgerStrings.rebalance), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'zxq-test');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      await tester.drag(
        find.text(LedgerStrings.transactions),
        const Offset(0, -340),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(LedgerStrings.empty),
        findsOneWidget,
        reason: tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data)
            .join(', '),
      );
      await tester.ensureVisible(find.text(LedgerStrings.clear));
      await tester.tap(find.text(LedgerStrings.clear));
      await tester.pumpAndSettle();
      expect(find.text(LedgerStrings.empty), findsNothing);
      final before = await db.select(db.categoryBranchMap).get();
      container.read(appRouterProvider).go('/settings/plan');
      await tester.pumpAndSettle();
      expect(find.text(PlanStrings.mapping), findsNothing);
      expect(
        await db.select(db.categoryBranchMap).get(),
        hasLength(before.length),
      );
      await container
          .read(planCommandsProvider)
          .mapCategory(before.first.categoryId, null);
      expect(
        await db.select(db.categoryBranchMap).get(),
        hasLength(before.length - 1),
      );
      expect(
        (await db.select(db.containers).getSingle()).cachedBalance,
        200000,
      );
    },
  );
}
