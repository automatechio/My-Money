import 'package:drift/drift.dart';
import 'package:rasid/data/database/app_database.dart';

/// Queries the single settings row without applying presentation logic.
final class SettingsDao {
  const SettingsDao(this.db);
  final AppDatabase db;
  Stream<SettingsRecord> watch() =>
      (db.select(db.settings)..where((row) => row.id.equals(1))).watchSingle();
  Future<int> updateTheme(String mode, DateTime now) =>
      (db.update(db.settings)..where((row) => row.id.equals(1))).write(
        SettingsCompanion(themeMode: Value(mode), updatedAt: Value(now)),
      );
}
