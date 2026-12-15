import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/data/repositories/backup_repository.dart';

final backupServiceProvider = Provider(
  (ref) => BackupService(BackupRepository(ref.watch(appDatabaseProvider))),
);

class BackupService {
  const BackupService(
    this.repository, {
    this.channel = const MethodChannel('rasid/storage'),
  });
  final BackupRepository repository;
  final MethodChannel channel;
  Future<bool> export() async =>
      await channel.invokeMethod<String>('export', await repository.export()) !=
      null;
  Future<String?> importFile() async {
    final raw = await channel.invokeMethod<String>('import');
    if (raw != null) await repository.validate(raw);
    return raw;
  }

  Future<void> restore(String raw) => repository.restore(raw);
}
