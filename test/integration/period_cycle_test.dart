import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/backup_repository.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/data/repositories/drift_entry_repository.dart';
import 'package:rasid/data/repositories/month_end_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/carry.dart';

import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';

void main() {
  test('1.0.4 backup to early salary, two wallets, coverage, close, activation and independent restore', () async {
    final day = DateTime(2027, 2, 5),
        payday = DateTime(2027, 2, 26),
        march = DateTime(2027, 3);
    final db = AppDatabase(
      NativeDatabase.memory(),
      clock: FixedAppClock(march),
    );
    addTearDown(db.close);
    final backup = BackupRepository(db);
    final legacy = jsonDecode(
      File('test/fixtures/legacy_v1.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    await backup.restore(jsonEncode(legacy['backup']));
    final repo = PlanRepository(db);
    final old = (await repo.watchPlans().first).singleWhere(
      (p) => p.status == 'closed',
    );
    final end = MonthEndRepository(db);
    final original = (await end.review(old.id)).data;
    final first = (await db.select(db.containers).getSingle()).id;
    final second = (await DriftContainerRepository(db).create(
      const ContainerDetails(
        name: 'Second',
        icon: 'wallet',
        color: '#123456',
        type: ContainerType.cash,
      ),
      Money.zero,
    ) as Success<MoneyContainer>).value.id;
    final id = (await repo.create(
      day,
      rules: const [
        TemplateRule('Basics', BranchKind.spend, LimitMode.fixed, 40000),
        TemplateRule('Other', BranchKind.spend, LimitMode.fixed, 30000),
        TemplateRule('Reserve', BranchKind.save, LimitMode.remainder, null),
      ],
    ) as Success<String>).value;
    final next = (await repo.create(
      march,
      rules: await repo.rulesFor(id),
    ) as Success<String>).value;
    Money m(int n) => Money.piastres(n);
    Future<void> pay(String key, DateTime date, int amount) async {
      expect(
        await repo.addIncome(
          key,
          containerId: second,
          amount: m(amount),
          date: date,
          label: 'Deposit',
        ),
        isA<Success<void>>(),
      );
    }

    await pay(id, day, 100000);
    expect(await repo.activate(id), isA<Success<void>>());
    await pay(next, payday, 120000);
    final rows = await repo.limits(id).first;
    final a = rows.first.branchId, b = rows[1].branchId;
    final ledger = DriftEntryRepository(db);
    for (final (wallet, amount, donation) in [
      (first, 35000, 0),
      (second, 15000, 10000),
    ]) {
      expect(
        await ledger.recordPurchase(
          EntryDraft(
            containerId: wallet,
            branchId: a,
            amount: m(amount),
            title: 'Expense',
            occurredAt: payday,
            coverage: donation == 0 ? {} : {b: m(donation)},
          ),
        ),
        isA<Success<void>>(),
      );
    }
    final review = await end.review(id);
    final refs = (review.data['entries']! as List).cast<List<Object?>>();
    expect(refs.map((r) => r[1]), unorderedEquals([100000, -35000, -15000]));
    expect((await end.review(next)).data['entries'], hasLength(1));
    expect(review.income, m(100000));
    expect(review.saved, m(30000));
    expect(review.actions[1].remaining, m(20000));
    final transactions = await db.select(db.entries).get();
    final balances = {
      for (final w in await db.select(db.containers).get())
        w.id: w.cachedBalance,
    };
    expect(balances, {first: 765000, second: 205000});
    expect(
      await end.settle(review, {
        b: (mode: CarryMode.funded, bp: 10000, target: b),
      }),
      isA<Success<void>>(),
    );
    expect(await repo.activate(next), isA<Success<void>>());
    expect((await repo.limits(next).first)[1].effectiveLimit, 50000);
    expect(await db.select(db.entries).get(), transactions);
    final raw = await backup.export();
    final other = AppDatabase(
      NativeDatabase.memory(),
      clock: FixedAppClock(march),
    );
    addTearDown(other.close);
    final restored = BackupRepository(other);
    await restored.restore(raw);
    expect(await other.select(other.entries).get(), transactions);
    expect({
      for (final w in await other.select(other.containers).get())
        w.id: w.cachedBalance,
    }, balances);
    expect((await MonthEndRepository(other).review(old.id)).data, original);
    expect(
      (await MonthEndRepository(other).review(id)).data,
      (await end.review(id)).data,
    );
    expect(await other.planLimitIssues(), 0);
    final corrupt = jsonDecode(raw) as Map<String, dynamic>;
    final data = corrupt['data'] as Map<String, dynamic>;
    final changed = (data['planBranchLimits'] as List)
        .cast<Map<String, dynamic>>()
        .singleWhere((l) => l['carry_spec'] != null);
    changed['carried_in'] = 20001;
    await expectLater(restored.restore(jsonEncode(corrupt)), throwsA(anything));
    expect(await other.select(other.entries).get(), transactions);
    expect(await other.planLimitIssues(), 0);
  });
}
