import 'package:flutter_test/flutter_test.dart';

import 'package:rasid/main.dart';

void main() {
  testWidgets('app launches to a blank screen', (WidgetTester tester) async {
    await tester.pumpWidget(const RasidApp());

    expect(find.byType(RasidApp), findsOneWidget);
  });
}
