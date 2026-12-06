import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/core/constants/app_constants.dart';
import 'package:rasid/data/database/app_database.dart';

/// One application-owned database per provider container.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final executor = LazyDatabase(() async {
    const channel = MethodChannel('rasid/storage');
    final directory = await channel.invokeMethod<String>('databaseDirectory');
    if (directory == null || directory.isEmpty) {
      throw StateError('Database directory unavailable');
    }
    return NativeDatabase.createInBackground(
      File(
        '$directory${Platform.pathSeparator}${AppConstants.databaseFileName}',
      ),
    );
  });
  final database = AppDatabase(executor);
  ref.onDispose(database.close);
  return database;
});
