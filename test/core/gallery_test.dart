// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/main.dart';

void main() {
  testWidgets('debug gallery opens and changes theme', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RasidApp()));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/_gallery');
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
    expect(tester.takeException(), isNull);
  });
}
