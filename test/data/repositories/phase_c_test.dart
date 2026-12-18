import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/backup_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';

typedef Json = Map<String, dynamic>;
void main() {
  final fixture = jsonDecode(
    File('test/fixtures/legacy_v1.json').readAsStringSync(),
  ) as Json;
  final old = fixture['backup'] as Json;
  final raw = jsonEncode(old);
  final data = old['data'] as Json;
  AppDatabase open({
    bool upgrade = false,
    bool v2 = false,
    bool v3 = false,
    File? file,
    bool invalid = false,
    bool reopen = false,
  }) {
    final path =
        file ??
        File(
          '${Directory.systemTemp.createTempSync('rasid-c-').path}/test.sqlite',
        );
    if (file == null) {
      addTearDown(() => path.parent.deleteSync(recursive: true));
    }
    final db = AppDatabase(
      NativeDatabase(
        path,
        setup: (sql) {
          if (reopen) {
            expect(sql.select('PRAGMA user_version').first.values.single, 1);
            expect(
              sql
                  .select('PRAGMA table_info(plan_branch_limits)')
                  .map((r) => r['name']),
              isNot(contains('alert_at_bp')),
            );
            expect(
              sql
                  .select('SELECT COUNT(*) FROM plan_branch_limits')
                  .single
                  .values
                  .first,
              (data['planBranchLimits'] as List).length,
            );
            sql.execute("UPDATE branches SET name='Repaired' WHERE name=''");
            return;
          }
          if (!upgrade) return;
          for (final statement in fixture['ddl'] as List) {
            sql.execute(statement as String);
          }
          for (final item in BackupRepository.tables.entries) {
            for (final row in (data[item.key] as List).cast<Json>()) {
              final values = [
                for (final e in row.entries)
                  if (e.key.endsWith('_at') && e.value != null)
                    DateTime.parse(e.value as String).millisecondsSinceEpoch
                  else
                    e.value,
              ];
              sql.execute(
                'INSERT INTO ${item.value} (${row.keys.join(',')}) VALUES (${List.filled(values.length, '?').join(',')})',
                values,
              );
            }
          }
          if (invalid) {
            sql.execute(
              "UPDATE branches SET name='' WHERE id=(SELECT branch_id FROM plan_branch_limits LIMIT 1)",
            );
          }
          if (v2 || v3) {
            for (final c in AppDatabase.snapshotColumns) {
              sql.execute(
                'ALTER TABLE plan_branch_limits ADD COLUMN $c ${c == "alert_at_bp" ? "INTEGER" : "TEXT"}',
              );
            }
            final names = AppDatabase.snapshotColumns.join(',');
            sql.execute(
              'UPDATE plan_branch_limits SET ($names)=(SELECT $names FROM branches WHERE id=branch_id)',
            );
            sql.execute(
              "UPDATE plan_branch_limits SET name='Historical label'",
            );
          }
          if (v3) {
            for (final (name, definition) in [
              ('entries', "coverage TEXT NOT NULL DEFAULT '{}'"),
              ('entries', 'installment TEXT'),
              ('entries', 'item_extra INTEGER NOT NULL DEFAULT 0'),
              ('monthly_plans', 'rules_version INTEGER NOT NULL DEFAULT 1'),
              ('plan_branch_limits', "schedule TEXT NOT NULL DEFAULT '[]'"),
              ('plan_branch_limits', 'sum_items INTEGER NOT NULL DEFAULT 0'),
            ]) {
              sql.execute('ALTER TABLE $name ADD COLUMN $definition');
            }
          }
          sql.execute(
            'PRAGMA user_version=${v3
                ? 3
                : v2
                ? 2
                : 1}',
          );
        },
      ),
      clock: FixedAppClock(DateTime(2027, 1, 2)),
    );
    if (!invalid) addTearDown(db.close);
    return db;
  }

  test(
    'failed upgrade rolls back all columns and can be retried on disk',
    () async {
      final dir = Directory.systemTemp.createTempSync('rasid-rollback-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/failed.sqlite');
      final broken = open(upgrade: true, file: file, invalid: true);
      try {
        await expectLater(
          broken.select(broken.monthlyPlans).get(),
          throwsA(isA<StateError>()),
        );
      } finally {
        await broken.close();
      }
      final retry = open(file: file, reopen: true);
      expect(await retry.select(retry.monthlyPlans).get(), hasLength(2));
      expect(await retry.planLimitIssues(), 0);
    },
  );

  test('v2 snapshots survive disk upgrade and v2 backup restore', () async {
    final db = open(upgrade: true, v2: true);
    final backup = BackupRepository(db);
    final doc = jsonDecode(await backup.export()) as Json;
    doc['appSchemaVersion'] = 2;
    for (final entry in BackupRepository.tables.entries) {
      for (final row
          in ((doc['data'] as Json)[entry.key] as List).cast<Json>()) {
        row.remove(AppDatabase.phaseEColumns[entry.value]);
        for (final c in AppDatabase.phaseDColumns[entry.value] ?? <String>{}) {
          row.remove(c);
        }
      }
    }
    await backup.restore(jsonEncode(doc));
    expect(
      (await db.select(db.planBranchLimits).get()).map((l) => l.name),
      everyElement('Historical label'),
    );
    expect(
      (await db.select(db.monthlyPlans).get()).map((p) => p.rulesVersion),
      everyElement(1),
    );
    expect(await db.planLimitIssues(), 0);
  });
  test('v3 disk upgrade and backup preserve each period without a fabricated report', () async {
    final db = open(upgrade: true, v3: true);
    final backup = BackupRepository(db);
    final doc = jsonDecode(await backup.export()) as Json;
    doc['appSchemaVersion'] = 3;
    for (final entry in BackupRepository.tables.entries) {
      final field = AppDatabase.phaseEColumns[entry.value];
      if (field == null) continue;
      for (final row
          in ((doc['data'] as Json)[entry.key] as List).cast<Json>()) {
        expect(row.remove(field), isNull);
      }
    }
    final before = await db.select(db.monthlyPlans).get();
    await backup.restore(jsonEncode(doc));
    expect(await db.select(db.monthlyPlans).get(), before);
  });
  for (final upgrade in [true, false]) {
    test(
      upgrade
          ? 'real v1 schema upgrades with all rows intact'
          : 'v1 backup restores with complete snapshots',
      () async {
        final db = open(upgrade: upgrade);
        final backups = BackupRepository(db);
        if (!upgrade) await backups.restore(raw);
        final after = jsonDecode(await backups.export()) as Json;
        expect(after['appSchemaVersion'], 4);
        final actual = after['data'] as Json;
        for (final key in data.keys) {
          final rows = (actual[key] as List).cast<Json>();
          for (final r in rows) {
            if (key == 'monthlyPlans') {
              expect(r.remove('closing_report'), isNull);
            }
            if (key == 'planBranchLimits') {
              expect(r.remove('carry_spec'), isNull);
            }
            if (key == 'monthlyPlans') expect(r.remove('rules_version'), 1);
            if (key == 'entries') {
              expect(r.remove('coverage'), '{}');
              expect(r.remove('installment'), isNull);
              expect(r.remove('item_extra'), 0);
            }
            if (key == 'planBranchLimits') {
              expect(r.remove('schedule'), '[]');
              expect(r.remove('sum_items'), 0);
            }
          }
          if (key == 'planBranchLimits') {
            for (final r in rows) {
              final b = (data['branches'] as List).cast<Json>().singleWhere(
                (b) => b['id'] == r['branch_id'],
              );
              for (final c in AppDatabase.snapshotColumns) {
                expect(r.remove(c), b[c], reason: c);
              }
            }
          }
          expect(rows, data[key], reason: key);
        }
        expect(await db.planLimitIssues(), 0);
        expect(
          await db.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
      },
    );
  }
  test('copies historical settings, not income or balances, including after restore', () async {
    final db = open(upgrade: true);
    final repo = PlanRepository(db);
    final closed = (await repo.watchPlans().first).singleWhere(
      (p) => p.status == 'closed',
    );
    final rows = await repo.limits(closed.id).first;
    final original = rows.first;
    await db.customStatement(
      "UPDATE branches SET name='Changed', icon='bank',alert_at_bp=1234,is_archived=1 WHERE id=?",
      [original.branchId],
    );
    final copy = (await repo.create(
      DateTime(2027, 3, 27),
      rules: await repo.rulesFor(closed.id),
    ) as Success<String>).value;
    final cloned = await repo.limits(copy).first;
    expect(cloned.map((r) => r.name), rows.map((r) => r.name));
    expect(cloned.first.icon, original.icon);
    expect(cloned.first.alertAtBp, original.alertAtBp);
    expect(
      cloned.map(
        (r) => (
          r.kind,
          r.color,
          r.monthEndRule,
          r.linkedContainerId,
          r.limitMode,
          r.limitValue,
          r.sortOrder,
        ),
      ),
      rows.map(
        (r) => (
          r.kind,
          r.color,
          r.monthEndRule,
          r.linkedContainerId,
          r.limitMode,
          r.limitValue,
          r.sortOrder,
        ),
      ),
    );
    expect(
      cloned.every(
        (r) =>
            r.carriedIn == 0 &&
            r.effectiveLimit == (r.limitMode == 'fixed' ? r.limitValue : 0),
      ),
      true,
    );
    expect(await repo.incomes(copy).first, isEmpty);
    expect(
      await repo.editLimit(copy, original.branchId, LimitMode.fixed, 100),
      isA<Success<void>>(),
    );
    final updated = (await repo.limits(copy).first).first;
    Future<Result<void>> adjust(PlanBranchLimitRecord source) =>
        repo.editSettings(
          source,
          name: 'Edited only here',
          icon: 'bank',
          color: '#123456',
          alert: 6200,
          rule: MonthEndRule.rollover,
          linked: null,
          mode: LimitMode.fixed,
          value: 100,
        );
    expect(await adjust(updated), isA<Success<void>>());
    expect(await adjust(original), isA<FailureResult<void>>());
    expect(await adjust(updated), isA<FailureResult<void>>());
    final edited = (await repo.rulesFor(copy)).first;
    expect(edited.name, 'Edited only here');
    expect(edited.alertAtBp, 6200);
    expect(edited.monthEndRule, 'rollover');
    expect(
      (await repo.create(
        DateTime(2027, 3, 27),
        rules: await repo.rulesFor(copy),
      )),
      isA<FailureResult<String>>(),
    );
    final backup = BackupRepository(db);
    await backup.restore(await backup.export());
    expect(await repo.limits(closed.id).first, rows);
    expect((await repo.watchUsage(closed.id).first).first.name, original.name);
    expect((await db.select(db.containers).getSingle()).cachedBalance, 800000);
  });
  test(
    'bad snapshots and unknown schemas leave the old database untouched',
    () async {
      final db = open(upgrade: true);
      final backup = BackupRepository(db);
      final before = jsonDecode(await backup.export()) as Json;
      for (final change in ['invalid', 'future', 'outOfPeriod']) {
        final invalid = jsonDecode(jsonEncode(before)) as Json;
        if (change == 'future') {
          invalid['appSchemaVersion'] = 99;
        } else if (change == 'outOfPeriod') {
          final entries = ((invalid['data'] as Json)['entries'] as List)
              .cast<Json>();
          entries.firstWhere(
            (r) => r['plan_income_id'] != null,
          )['occurred_at'] = '2025-01-01T00:00:00.000Z';
        } else {
          ((invalid['data'] as Json)['planBranchLimits'] as List)
                  .cast<Json>()
                  .first['alert_at_bp'] =
              0;
        }
        await expectLater(
          backup.restore(jsonEncode(invalid)),
          throwsA(anything),
        );
        expect(
          (jsonDecode(await backup.export()) as Json)['data'],
          before['data'],
        );
      }
    },
  );
  test('early deposit is posted once, assigned only to next period', () async {
    final db = open(upgrade: true);
    final repo = PlanRepository(db);
    final january = (await repo.watchPlans().first).singleWhere(
      (p) => p.status == 'draft',
    );
    final wallet = (await db.select(db.containers).getSingle()).id;
    final start = DateTime.parse(january.periodStart);
    final date = DateTime(start.year, start.month, start.day - 1, 12);
    final link = await repo.addIncome(
      january.id,
      containerId: wallet,
      amount: const Money.piastres(800000),
      label: 'Early',
      date: date,
    );
    expect(link, isA<Success<String>>());
    final e = (await db.select(db.entries).get()).singleWhere(
      (e) => e.title == 'Early',
    );
    expect(e.occurredAt.toLocal(), date);
    expect(
      (await repo.watchPlans().first)
          .singleWhere((p) => p.status == 'closed')
          .totalIncome,
      800000,
    );
    expect((await db.select(db.containers).getSingle()).cachedBalance, 1600000);
    expect(
      await repo.linkExisting(january.id, e),
      isA<FailureResult<String>>(),
    );
    await repo.detachIncome((link as Success<String>).value);
    final ready = (await repo.sources(january.id, wallet).first).singleWhere(
      (r) => r.id == e.id,
    );
    expect(await repo.linkExisting(january.id, ready), isA<Success<String>>());
    expect((await db.select(db.containers).getSingle()).cachedBalance, 1600000);
    // Spent before the boundary, leaving less than the early deposit.
    await db
        .into(db.entries)
        .insert(
          EntriesCompanion.insert(
            id: 'spent',
            containerId: wallet,
            kind: 'purchase',
            amount: -900000,
            title: 'Spent',
            occurredAt: date,
            createdAt: date,
            updatedAt: date,
          ),
        );
    final result = await repo.activate(january.id);
    expect(
      ((result as FailureResult<void>).failure as EarlyFundingFailure)
          .shortfall
          .value,
      100000,
    );
    expect((await repo.watchPlans().first).first.status, 'draft');
    await db.customStatement(
      "UPDATE entries SET deleted_at=? WHERE id='spent'",
      [date.millisecondsSinceEpoch],
    );
    expect(await repo.activate(january.id), isA<Success<void>>());
  });
}
