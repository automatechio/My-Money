import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/backup_repository.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';

void main() {
  test(
    'restore verifies the entire file before replacing any records',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftContainerRepository(db);
      final backup = BackupRepository(db);
      for (var i = 0; i < 60; i++) {
        await repo.create(
          ContainerDetails(
            name: 'Wallet $i',
            icon: 'wallet',
            color: '#123456',
            type: ContainerType.cash,
          ),
          Money.piastres(i),
        );
      }
      final original = await backup.export();
      await repo.create(
        const ContainerDetails(
          name: 'Keep',
          icon: 'wallet',
          color: '#123456',
          type: ContainerType.cash,
        ),
        Money.zero,
      );
      for (final pair in {
        'kind': 'bad',
        'container_id': 'missing',
        'amount': 4.5,
        'deleted_at': 'bad',
        'id': null,
        'transfer_group_id': 'bad',
      }.entries) {
        final doc = jsonDecode(original) as Map<String, dynamic>;
        final data = doc['data'] as Map<String, dynamic>;
        final entry =
            (data['entries'] as List<dynamic>).first as Map<String, dynamic>;
        entry[pair.key] = pair.value;
        await expectLater(backup.restore(jsonEncode(doc)), throwsA(anything));
        expect((await repo.watchActive().first).length, 61);
      }
      await backup.restore(original);
      expect((await repo.watchActive().first).length, 60);
      expect(
        (await repo.watchNetWorth().first)['EGP'],
        const Money.piastres(1770),
      );
    },
  );
}
