import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/data/database/app_database.dart';

ProviderContainer testContainer() => ProviderContainer(
  overrides: [
    appDatabaseProvider.overrideWith((ref) {
      final db = AppDatabase(NativeDatabase.memory());
      ref.onDispose(db.close);
      return db;
    }),
  ],
);
