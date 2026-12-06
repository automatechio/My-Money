import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/data/database/daos/settings_dao.dart';
import 'package:rasid/data/repositories/settings_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('platform directory is used and the selected theme survives a new provider container', () async {
    final dir = await Directory.systemTemp.createTemp('rasid-platform-');
    const channel = MethodChannel('rasid/storage');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => dir.path);
    final first = ProviderContainer();
    try {
      final db = first.read(appDatabaseProvider);
      final repo = SettingsRepository(SettingsDao(db));
      await repo.updateTheme(ThemePreference.light);
      expect(File('${dir.path}/rasid.sqlite').existsSync(), isTrue);
      await db.close();
      first.dispose();
      final second = ProviderContainer();
      try {
        final reopened = second.read(appDatabaseProvider);
        expect(
          await SettingsRepository(SettingsDao(reopened)).watchTheme().first,
          ThemePreference.light,
        );
        await second.read(appDatabaseProvider).close();
      } finally {
        second.dispose();
      }
    } finally {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      if (await dir.exists()) await dir.delete(recursive: true);
    }
  });
}
