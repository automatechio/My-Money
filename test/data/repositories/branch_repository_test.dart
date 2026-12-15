import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/branch_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';

void main() {
  test('branch constraints, ordering and category suggestions follow archive status', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = BranchRepository(db);
    Future<Result<String>> create(
      String name, {
      int alert = 8000,
      String? linked,
    }) => repo.save(
      name: name,
      icon: 'wallet',
      color: '#123456',
      kind: BranchKind.spend,
      mode: LimitMode.percent,
      value: 1000,
      alertAtBp: alert,
      linked: linked,
    );
    expect(await create(' food '), isA<FailureResult<String>>());
    expect(await create('Travel', alert: 0), isA<FailureResult<String>>());
    expect(
      await create('Travel', linked: 'absent'),
      isA<FailureResult<String>>(),
    );
    final id = (await create('Travel') as Success<String>).value;
    await repo.rename(id, 'Trips');
    final category = (await repo.categories().first).first.id;
    await repo.mapCategory(category, id);
    expect((await repo.mappings().first)[category], id);
    await repo.archive(id);
    expect((await repo.mappings().first)[category], isNull);
    await repo.restore(id);
    expect((await repo.mappings().first)[category], id);
    final ids = (await repo.watch().first)
        .map((b) => b.id)
        .toList()
        .reversed
        .toList();
    await repo.reorder(ids);
    expect((await repo.watch().first).first.name, 'Trips');
    await repo.mapCategory(category, null);
    expect((await repo.mappings().first)[category], isNull);
  });
}
