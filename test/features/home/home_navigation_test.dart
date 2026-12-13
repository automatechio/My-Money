// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/main.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

import '../../fixtures/test_container.dart';

void main() {
  testWidgets('creating from empty home updates its card and total', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = testContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const RasidApp()),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.createFirstContainer));
    await tester.pumpAndSettle();
    final name = find.descendant(
      of: find.byKey(const ValueKey('container-name')),
      matching: find.byType(TextField),
    );
    await tester.enterText(name, 'Wallet');
    await tester.enterText(
      find.byKey(const ValueKey('container-opening')),
      '125.50',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    final save = find.byKey(const ValueKey('container-save'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Wallet'), findsOneWidget);
    final total = tester.widget<AnimatedMoneyText>(
      find.byKey(const ValueKey('home-total-EGP')),
    );
    expect(total.money, const Money.piastres(12550));
    expect(find.byKey(const ValueKey('home-empty')), findsNothing);
  });
}
