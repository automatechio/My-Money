import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/theme/theme_controller.dart';
import 'package:rasid/domain/enums/database_enums.dart';

import '../fixtures/test_container.dart';

void main() {
  test(
    'rapid selections serialize writes and leave the final choice persisted',
    () async {
      final container = testContainer();
      addTearDown(container.dispose);
    final subscription = container.listen(themeControllerProvider, (_, _) {});
    addTearDown(subscription.close);
      expect(
        await container.read(themeControllerProvider.future),
        AppThemeMode.dark,
      );
      final controller = container.read(themeControllerProvider.notifier);
      final results = await Future.wait([
        controller.select(AppThemeMode.light),
        controller.select(AppThemeMode.midnightGold),
        controller.select(AppThemeMode.system),
      ]);
      expect(results.every((result) => result is Success<void>), isTrue);
      final repository = container.read(settingsRepositoryProvider);
      expect(await repository.watchTheme().first, ThemePreference.system);
    },
  );
}
