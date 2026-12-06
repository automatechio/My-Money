import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/daos/settings_dao.dart';
import 'package:rasid/data/repositories/settings_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';

enum AppThemeMode { system, light, dark, midnightGold }

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(SettingsDao(ref.watch(appDatabaseProvider))),
);

final themeControllerProvider =
    StreamNotifierProvider<ThemeController, AppThemeMode>(ThemeController.new);

/// Observes committed settings and serializes concurrent selections.
class ThemeController extends StreamNotifier<AppThemeMode> {
  Future<void> _pending = Future.value();

  @override
  Stream<AppThemeMode> build() => ref
      .watch(settingsRepositoryProvider)
      .watchTheme()
      .map(
        (preference) => switch (preference) {
          ThemePreference.system => AppThemeMode.system,
          ThemePreference.light => AppThemeMode.light,
          ThemePreference.dark => AppThemeMode.dark,
          ThemePreference.midnightGold => AppThemeMode.midnightGold,
        },
      );

  Future<Result<void>> select(AppThemeMode mode) {
    final repository = ref.read(settingsRepositoryProvider);
    final preference = switch (mode) {
      AppThemeMode.system => ThemePreference.system,
      AppThemeMode.light => ThemePreference.light,
      AppThemeMode.dark => ThemePreference.dark,
      AppThemeMode.midnightGold => ThemePreference.midnightGold,
    };
    final result = _pending.then((_) => repository.updateTheme(preference));
    _pending = result.then((_) {});
    return result;
  }
}
