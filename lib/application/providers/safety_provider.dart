import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/strings/safety_strings.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/database/daos/settings_dao.dart';
import 'package:rasid/data/repositories/backup_repository.dart';

final safetyProvider = Provider(
  (ref) => AppLockService(ref.watch(appDatabaseProvider)),
);
final safetySettingsProvider = StreamProvider(
  (ref) => SettingsDao(ref.watch(appDatabaseProvider)).watch(),
);

class AppLockService {
  AppLockService(this.db);
  final AppDatabase db;
  static const channel = MethodChannel('rasid/storage');
  static const storage = FlutterSecureStorage();
  Future<void> _update(SettingsCompanion data) async {
    await db.update(db.settings).write(data);
  }

  Future<void> hide(bool value) => _update(
    SettingsCompanion(
      hideBalances: Value(value ? 1 : 0),
      updatedAt: Value(db.clock.nowUtc()),
    ),
  );
  Future<String> _derive(String pin, [String? salt]) async => (await channel
      .invokeMethod<String>('derive', {'pin': pin, 'salt': salt}))!;
  Future<void> enable(String pin, bool bio, int minutes) async {
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) throw const FormatException();
    await storage.write(key: 'pin', value: await _derive(pin));
    await storage.write(key: 'bio', value: bio.toString());
    await storage.write(key: 'timeout', value: minutes.toString());
    await _update(const SettingsCompanion(lockEnabled: Value(1)));
  }

  Future<void> disable(String pin) async {
    if (!await verify(pin)) throw const FormatException();
    await _update(const SettingsCompanion(lockEnabled: Value(0)));
    await storage.delete(key: 'pin');
  }

  Future<bool> verify(String pin) async {
    final original = await storage.read(key: 'pin');
    if (original == null || pin.length != 6) return false;
    final candidate = await _derive(pin, original.split(':').first);
    if (original.length != candidate.length) return false;
    var diff = 0;
    for (var i = 0; i < original.length; i++) {
      diff |= original.codeUnitAt(i) ^ candidate.codeUnitAt(i);
    }
    return diff == 0;
  }

  Future<bool> biometric() async =>
      await storage.read(key: 'bio') == 'true' &&
      await LocalAuthentication().authenticate(
        localizedReason: SafetyStrings.biometricReason,
        biometricOnly: true,
      );
  Future<int> timeout() async =>
      int.tryParse(await storage.read(key: 'timeout') ?? '') ?? 0;
  Future<bool> export() async =>
      await channel.invokeMethod<String>(
        'export',
        await BackupRepository(db).export(),
      ) !=
      null;
  Future<String?> importFile() async {
    final raw = await channel.invokeMethod<String>('import');
    if (raw != null) await BackupRepository(db).validate(raw);
    return raw;
  }

  Future<void> restore(String raw) => BackupRepository(db).restore(raw);
}
