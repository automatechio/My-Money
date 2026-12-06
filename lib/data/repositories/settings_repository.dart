import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/daos/settings_dao.dart';
import 'package:rasid/domain/enums/database_enums.dart';

/// Persists and observes the user's theme preference.
final class SettingsRepository {
  const SettingsRepository(this.dao, {this.clock = const SystemAppClock()});
  final SettingsDao dao;
  final AppClock clock;
  Stream<ThemePreference> watchTheme() => dao.watch().map(
    (record) => ThemePreference.values.firstWhere(
      (mode) => mode.sqlValue == record.themeMode,
    ),
  );
  Future<Result<void>> updateTheme(ThemePreference mode) async {
    try {
      final count = await dao.updateTheme(mode.sqlValue, clock.nowUtc());
      return count == 1
          ? const Success(null)
          : const FailureResult(StorageFailure());
    } on Exception {
      return const FailureResult(StorageFailure());
    }
  }
}
