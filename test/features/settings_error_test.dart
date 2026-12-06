import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/features/shell/presentation/app_shell.dart';
import 'package:rasid/main.dart';

import '../fixtures/test_container.dart';

void main() {
  testWidgets(
    'reports storage errors rather than claiming the theme was saved',
    (tester) async {
      final container = testContainer();
      addTearDown(container.dispose);
      await tester.runAsync(
        () => container
            .read(appDatabaseProvider)
            .customStatement('DELETE FROM settings WHERE id = 1'),
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const RasidApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AppTabBar),
          matching: find.text(AppStrings.settings),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.settingsError), findsOneWidget);
      await tester.tap(find.text(AppStrings.light));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.settingsSaveError), findsOneWidget);
    },
  );
}
