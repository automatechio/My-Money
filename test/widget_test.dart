import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rasid/main.dart';

import 'fixtures/test_container.dart';

void main() {
  testWidgets('app launches to the shell', (WidgetTester tester) async {
    final container = testContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const RasidApp()),
    );

    expect(find.byType(RasidApp), findsOneWidget);
  });
}
