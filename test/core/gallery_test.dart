// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/main.dart';
import 'package:rasid/navigation/app_router.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

import '../fixtures/test_container.dart';

void main() {
  testWidgets('debug gallery opens and changes theme', (tester) async {
    final container = testContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const RasidApp()),
    );
    container.read(appRouterProvider).go('/_gallery');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Component gallery'), findsWidgets);
    await tester.tap(find.text('Light'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
      Theme.of(tester.element(find.text('Component gallery').first)).brightness,
      Brightness.light,
    );
    await tester.scrollUntilVisible(
      find.text('Change amount'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Change amount'));
    await tester.pump();
    expect(
      tester
          .widget<AnimatedMoneyText>(find.byType(AnimatedMoneyText))
          .money
          .value,
      125050,
    );
    await tester.scrollUntilVisible(
      find.text('Snackbar error'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Snackbar error'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.scrollUntilVisible(
      find.text('Sheet'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Sheet'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Done'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
