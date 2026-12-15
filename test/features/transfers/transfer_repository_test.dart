import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/data/repositories/drift_transfer_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/transfer_repository.dart';

void main() {
  late AppDatabase db;
  late DriftTransferRepository repo;
  late DriftContainerRepository wallets;
  late String a, b;
  final date = DateTime.utc(2026);
  Future<String> create(String name, int amount) async => (await wallets.create(
    ContainerDetails(
      name: name,
      icon: 'wallet',
      color: '#123456',
      type: ContainerType.cash,
    ),
    Money.piastres(amount),
  ) as Success<MoneyContainer>).value.id;
  TransferDraft draft({int amount = 200000, int fee = 1000}) => TransferDraft(
    from: a,
    to: b,
    amount: Money.piastres(amount),
    fee: Money.piastres(fee),
    date: date,
  );
  Future<int> balance(String id) async =>
      (await wallets.watchOne(id).first)!.balance.value;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftTransferRepository(db, clock: FixedAppClock(date));
    wallets = DriftContainerRepository(db);
    a = await create('Visa', 201000);
    b = await create('Wallet', 0);
  });
  tearDown(() async {
    expect((await db.integrityChecks()).values, everyElement(0));
    await db.close();
  });
  test('fee changes total and all sides delete and restore together', () async {
    final id = (await repo.create(draft()) as Success<String>).value;
    expect(await balance(a), 0);
    expect(await balance(b), 200000);
    expect(
      (await db.select(db.entries).get())
          .where((r) => r.transferGroupId == id)
          .map((r) => r.amount),
      unorderedEquals([-200000, 200000, -1000]),
    );
    await repo.softDelete(id);
    expect(await balance(a), 201000);
    expect(await balance(b), 0);
    await repo.restore(id);
    expect(await balance(a), 0);
    expect(await balance(b), 200000);
    await repo.edit(id, draft(amount: 100, fee: 0));
    await repo.softDelete(id);
    await repo.restore(id);
    expect(await balance(a), 200900);
    expect(await balance(b), 100);
    await repo.edit(id, draft(amount: 200, fee: 5));
    expect(await balance(a), 200795);
  });
  test('insufficient funds including fee rollback', () async {
    expect(
      (await repo.create(draft(fee: 1001)) as FailureResult<String>).failure,
      isA<InsufficientFundsFailure>(),
    );
    expect(await balance(a), 201000);
  });
  test('second insert failure rolls back first side', () async {
    await db.customStatement(
      "CREATE TRIGGER reject_credit BEFORE INSERT ON entries WHEN NEW.kind='transfer_in' BEGIN SELECT RAISE(ABORT, 'test'); END",
    );
    expect(await repo.create(draft()), isA<FailureResult<String>>());
    expect(await db.select(db.entries).get(), hasLength(2));
  });
  test(
    'archive requires exact balance and transfers all funds atomically',
    () async {
      expect(
        await repo.create(draft(fee: 0), archiveSource: true),
        isA<FailureResult<String>>(),
      );
      expect((await wallets.watchOne(a).first)!.archived, isFalse);
      expect(
        await repo.create(draft(), archiveSource: true),
        isA<Success<String>>(),
      );
      expect((await wallets.watchOne(a).first)!.archived, isTrue);
      expect(await balance(b), 200000);
    },
  );
}
