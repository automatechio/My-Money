import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/data/repositories/drift_entry_repository.dart';
import 'package:rasid/data/repositories/drift_reconciliation_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';
import 'package:rasid/domain/repositories/reconciliation_repository.dart';

void main() {
  late AppDatabase db;
  late DriftReconciliationRepository repo;
  late String id;
  late DriftContainerRepository wallets;
  final date = DateTime.utc(2026);
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    wallets = DriftContainerRepository(db);
    repo = DriftReconciliationRepository(db, clock: FixedAppClock(date));
    id = (await wallets.create(
      const ContainerDetails(
        name: 'Wallet',
        icon: 'wallet',
        color: '#112233',
        type: ContainerType.cash,
      ),
      const Money.piastres(124000),
    ) as Success<MoneyContainer>).value.id;
  });
  tearDown(() async {
    expect((await db.integrityChecks()).values, everyElement(0));
    await db.close();
  });
  for (final reason in ReconciliationReason.values) {
    test('record ${reason.name} with matching ledger', () async {
      final zero = reason == ReconciliationReason.checkedOk;
      final actual = Money.piastres(zero ? 124000 : 119000);
      expect(await repo.reconcile(id, actual, reason), isA<Success<void>>());
      final history = (await repo.history(id).first).single;
      expect(history.reason, reason);
      expect(history.difference.value, zero ? 0 : -5000);
      final wallet = (await wallets.watchOne(id).first)!;
      expect(wallet.balance, actual);
      expect(wallet.lastReconciledAt, date);
      final rows = (await db.select(db.entries).get()).where(
        (e) => e.reconciliationId != null,
      );
      expect(rows, hasLength(zero ? 0 : 1));
      if (!zero) {
        expect(
          rows.single.kind,
          reason == ReconciliationReason.forgottenExpense
              ? 'purchase'
              : 'adjustment',
        );
      }
    });
  }
  test('recomputes after subsequent income', () async {
    await DriftEntryRepository(db).recordIncome(
      EntryDraft(
        containerId: id,
        amount: const Money.piastres(1000),
        title: 'Test',
        occurredAt: date,
      ),
    );
    await repo.reconcile(
      id,
      const Money.piastres(119000),
      ReconciliationReason.unknown,
    );
    final check = (await repo.history(id).first).single;
    expect(check.expected.value, 125000);
    expect(check.difference.value, -6000);
  });
  test('adjustment failure rolls back reconciliation', () async {
    await db.customStatement(
      "CREATE TRIGGER reject_adjustment BEFORE INSERT ON entries BEGIN SELECT RAISE(ABORT,'test'); END",
    );
    expect(
      await repo.reconcile(id, Money.zero, ReconciliationReason.unknown),
      isA<FailureResult<void>>(),
    );
    expect(await repo.history(id).first, isEmpty);
    expect((await wallets.watchOne(id).first)!.lastReconciledAt, isNull);
  });
  test('due uses injected clock', () {
    final clock = FixedAppClock(date);
    expect(rebalanceDue(null, 14, clock), isTrue);
    expect(rebalanceDue(date, 14, clock), isFalse);
    expect(
      rebalanceDue(date.subtract(const Duration(days: 15)), 14, clock),
      isTrue,
    );
  });
}
