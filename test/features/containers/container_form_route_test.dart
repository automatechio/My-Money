// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/container_repository_provider.dart';
import 'package:rasid/application/providers/entry_repository_provider.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';
import 'package:rasid/main.dart';
import 'package:rasid/navigation/app_router.dart';

import '../../fixtures/test_container.dart';

void main() {
  testWidgets(
    'create and edit routes persist the real opening alongside subsequent income',
    (tester) async {
      final container = testContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const RasidApp(),
        ),
      );
      final router = container.read(appRouterProvider);
      router.go('/home/containers/new');
      await tester.pumpAndSettle();
      final name = find.descendant(
        of: find.byKey(const ValueKey('container-name')),
        matching: find.byType(TextField),
      );
      final opening = find.byKey(const ValueKey('container-opening'));
      final save = find.byKey(const ValueKey('container-save'));
      await tester.enterText(name, 'Test wallet');
      await tester.enterText(opening, '10.00');
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      final repository = container.read(containerRepositoryProvider);
      final created = (await tester.runAsync(
        () => repository.watchActive().first,
      ))!.single;
      expect(created.balance, const Money.piastres(1000));
      final income = await tester.runAsync(
        () => container
            .read(entryRepositoryProvider)
            .recordIncome(
              EntryDraft(
                containerId: created.id,
                amount: const Money.piastres(500),
                title: 'Income',
                occurredAt: DateTime.utc(2026),
              ),
            ),
      );
      expect(income, isA<Success<LedgerEntry>>());
      router.go('/home/containers/${created.id}/edit');
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(opening).controller!.text, '10.00');
      await tester.enterText(opening, '20.00');
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      final updated = await tester.runAsync(
        () => repository.watchOne(created.id).first,
      );
      expect(updated!.balance, const Money.piastres(2500));
      expect(
        (await tester.runAsync(
          () => repository.getOpeningAmount(created.id),
        ) as Success<Money>).value,
        const Money.piastres(2000),
      );
    },
  );
}
