import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/database/daos/settings_dao.dart';
import 'package:rasid/data/repositories/settings_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';

void main() {
  test(
    'watches updates and persists the selected theme across database reopen',
    () async {
      final dir = await Directory.systemTemp.createTemp('rasid-settings-');
      final file = File('${dir.path}/settings.sqlite');
      final db = AppDatabase(NativeDatabase(file));
      final repo = SettingsRepository(
        SettingsDao(db),
        clock: FixedAppClock(DateTime.utc(2026, 12, 7)),
      );
      try {
        final initial = Completer<ThemePreference>();
        final updated = Completer<ThemePreference>();
        final updates = repo.watchTheme().listen((value) {
          if (!initial.isCompleted) {
            initial.complete(value);
          } else if (!updated.isCompleted) {
            updated.complete(value);
          }
        });
        expect(
          await initial.future.timeout(const Duration(seconds: 5)),
          ThemePreference.dark,
        );
        expect(
          await repo.updateTheme(ThemePreference.midnightGold),
          isA<Success<void>>(),
        );
        expect(
          await updated.future.timeout(const Duration(seconds: 5)),
          ThemePreference.midnightGold,
        );
        await updates.cancel();
        final row = (await db.select(db.settings).get()).single;
        expect(row.updatedAt, DateTime.utc(2026, 12, 7));
        await db.close();
        final reopened = AppDatabase(NativeDatabase(file));
        try {
          expect(
            await SettingsRepository(SettingsDao(reopened)).watchTheme().first,
            ThemePreference.midnightGold,
          );
        } finally {
          await reopened.close();
        }
      } finally {
        if (await dir.exists()) await dir.delete(recursive: true);
      }
    },
  );
  test('returns a storage failure when the settings row is missing', () async {
    final db = AppDatabase(NativeDatabase.memory());
    try {
      await db.customStatement('DELETE FROM settings WHERE id = 1');
      final result = await SettingsRepository(SettingsDao(db))
          .updateTheme(ThemePreference.light);
      expect((result as FailureResult<void>).failure, isA<StorageFailure>());
    } finally {
      await db.close();
    }
  });
}
