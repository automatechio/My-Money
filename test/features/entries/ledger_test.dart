import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/application/providers/container_repository_provider.dart';
import 'package:rasid/application/providers/entry_repository_provider.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/repositories/activity_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';
import 'package:rasid/features/entries/ledger_controller.dart';

import '../../fixtures/test_container.dart';

void main() {
  test('5000 entries paginate in stable order and preserve balances across filtered pages', () async {
    final c = testContainer();
    addTearDown(c.dispose);
    final db = c.read(appDatabaseProvider);
    final repo = c.read(containerRepositoryProvider);
    final wallet = (await repo.create(
      const ContainerDetails(
        name: 'Wallet',
        icon: 'wallet',
        color: '#123456',
        type: ContainerType.cash,
      ),
      const Money.piastres(10000),
    ) as Success<MoneyContainer>).value;
    final when = DateTime(2032, 6, 1, 12);
    await db.customStatement(
      '''
WITH RECURSIVE nums(n) AS (SELECT 1 UNION ALL SELECT n+1 FROM nums WHERE n<5000)
INSERT INTO entries (id,container_id,kind,amount,title,occurred_at,created_at,updated_at)
SELECT printf('%05d',n),?,'purchase',-1,CASE WHEN n=10 THEN 'O''Brien' ELSE 'Food' END,?,1,1 FROM nums
''',
      [wallet.id, when.millisecondsSinceEpoch],
    );
    final ledger = ActivityRepository(db);
    final first = await ledger.watch(recent).first;
    expect(first, hasLength(50));
    expect(first.first.entry.id, '05000');
    expect(first.first.balance, const Money.piastres(5000));
    expect(first.first.daily, const Money.piastres(-5000));
    final next = await ledger.watch((
      containerId: wallet.id,
      categoryId: null,
      kind: null,
      incoming: null,
      start: null,
      end: null,
      search: '',
      limit: 100,
    )).first;
    expect(next[50].entry.id, '04950');
    final filtered = await ledger.watch((
      containerId: wallet.id,
      categoryId: null,
      kind: EntryKind.purchase,
      incoming: false,
      start: DateTime(2032, 6),
      end: DateTime(2032, 6, 2),
      search: "o'bRIEN",
      limit: 50,
    )).first;
    expect(filtered.single.balance, const Money.piastres(9990));
    expect(filtered.single.daily, const Money.piastres(-1));
  });
  test('delete undo and archive restore retain signed balances', () async {
    final c = testContainer();
    addTearDown(c.dispose);
    final repo = c.read(containerRepositoryProvider);
    final actions = c.read(ledgerActions);
    final wallet = (await repo.create(
      const ContainerDetails(
        name: 'Wallet',
        icon: 'wallet',
        color: '#123456',
        type: ContainerType.cash,
      ),
      const Money.piastres(10000),
    ) as Success<MoneyContainer>).value;
    final purchase =
        (await c
                    .read(entryRepositoryProvider)
                    .recordPurchase(
                      EntryDraft(
                        containerId: wallet.id,
                        amount: const Money.piastres(1200),
                        title: 'Food',
                        occurredAt: DateTime.utc(2030),
                      ),
                    )
                as Success<LedgerEntry>)
            .value;
    expect(await actions.remove(purchase.id), isTrue);
    expect(
      (await repo.watchOne(wallet.id).first)!.balance,
      const Money.piastres(10000),
    );
    expect(await actions.undo(purchase.id), isTrue);
    expect(
      (await repo.watchOne(wallet.id).first)!.balance,
      const Money.piastres(8800),
    );
    expect(await actions.archive(wallet.id, retain: false), isFalse);
    expect(await actions.archive(wallet.id, retain: true), isTrue);
    expect(await actions.remove(purchase.id), isFalse);
    expect(await actions.restore(wallet.id), isTrue);
    expect(
      (await repo.watchActive().first).single.balance,
      const Money.piastres(8800),
    );
  });
}
