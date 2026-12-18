import 'dart:convert';

import 'package:drift/drift.dart' show TableUpdate;
import 'package:drift/native.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/carry.dart';
import 'package:rasid/domain/engine/installment.dart';
import 'package:rasid/domain/enums/database_enums.dart';

typedef _Json = Map<String, Object?>;

class BackupRepository {
  const BackupRepository(this.db);
  final AppDatabase db;
  static const tables = {
    'containers': 'containers',
    'entries': 'entries',
    'reconciliations': 'reconciliations',
    'categories': 'categories',
    'branches': 'branches',
    'monthlyPlans': 'monthly_plans',
    'planBranchLimits': 'plan_branch_limits',
    'planIncomes': 'plan_incomes',
    'categoryBranchMap': 'category_branch_map',
    'settings': 'settings',
  };
  static const enums = <String, List<DatabaseEnum>>{
    'containers.type': ContainerType.values,
    'entries.kind': EntryKind.values,
    'reconciliations.reason': ReconciliationReason.values,
    'categories.direction': CategoryDirection.values,
    'branches.kind': BranchKind.values,
    'branches.limit_mode': LimitMode.values,
    'branches.month_end_rule': MonthEndRule.values,
    'monthly_plans.status': PlanStatus.values,
    'plan_branch_limits.kind': BranchKind.values,
    'plan_branch_limits.month_end_rule': MonthEndRule.values,
    'plan_branch_limits.limit_mode': LimitMode.values,
    'plan_incomes.distribution': IncomeDistribution.values,
    'settings.theme_mode': ThemePreference.values,
  };
  Future<String> export() => db.transaction(() async {
    final data = <String, Object?>{};
    for (final item in tables.entries) {
      final rows = await db.customSelect('SELECT * FROM ${item.value}').get();
      data[item.key] = [
        for (final row in rows)
          {
            for (final e in row.data.entries)
              e.key: e.key.endsWith('_at') && e.value != null
                  ? DateTime.fromMillisecondsSinceEpoch(
                      e.value as int,
                      isUtc: true,
                    ).toIso8601String()
                  : e.value,
          },
      ];
    }
    return jsonEncode({
      'format': 'rasid-backup',
      'version': 1,
      'appSchemaVersion': db.schemaVersion,
      'exportedAtUtc': db.clock.nowUtc().toIso8601String(),
      'data': data,
    });
  });
  Future<void> validate(String raw) async {
    final scratch = AppDatabase(NativeDatabase.memory());
    try {
      await BackupRepository(scratch)._replace(raw);
    } finally {
      await scratch.close();
    }
  }

  Future<void> restore(String raw) async {
    await validate(raw);
    await db.transaction(() async {
      await _replace(raw);
      await db.enableGuidance();
    });
    db.notifyUpdates({
      for (final table in db.allTables) TableUpdate.onTable(table),
    });
  }

  static void _check(bool ok) {
    if (!ok) throw const FormatException('Invalid backup');
  }

  Future<void> _replace(String raw) async {
    final doc = jsonDecode(raw) as _Json;
    _check(
      doc['format'] == 'rasid-backup' &&
          doc['version'] == 1 &&
          (doc['appSchemaVersion'] == db.schemaVersion ||
              doc['appSchemaVersion'] == 1 ||
              doc['appSchemaVersion'] == 2 ||
              doc['appSchemaVersion'] == 3) &&
          DateTime.parse(doc['exportedAtUtc']! as String).isUtc,
    );
    final data = doc['data']! as _Json;
    _check(data.length == tables.length);
    await db.transaction(() async {
      final settings = await db.select(db.settings).getSingle();
      await db.customStatement('PRAGMA defer_foreign_keys = ON');
      await db.customStatement('DELETE FROM notification_events');
      for (final table in tables.values.toList().reversed) {
        await db.customStatement('DELETE FROM $table');
      }
      for (final item in tables.entries) {
        final table = item.value;
        final columns = await db
            .customSelect('PRAGMA table_info($table)')
            .get();
        if (doc['appSchemaVersion'] != 4) {
          columns.removeWhere(
            (c) => AppDatabase.phaseEColumns[table] == c.read<String>('name'),
          );
        }
        if ((doc['appSchemaVersion']! as int) < 3) {
          columns.removeWhere(
            (c) =>
                AppDatabase.phaseDColumns[table]?.contains(
                  c.read<String>('name'),
                ) ??
                false,
          );
        }
        if (table == 'plan_branch_limits' && doc['appSchemaVersion'] == 1) {
          columns.removeWhere(
            (c) => AppDatabase.snapshotColumns.contains(c.read<String>('name')),
          );
        }
        final names = columns.map((c) => c.read<String>('name')).toList();
        final sql =
            'INSERT INTO $table (${names.join(',')}) VALUES (${List.filled(names.length, '?').join(',')})';
        for (final row in (data[item.key]! as List<Object?>).cast<_Json>()) {
          _check(row.length == names.length && names.every(row.containsKey));
          final values = <Object?>[];
          for (final c in columns) {
            final key = c.read<String>('name');
            Object? v = row[key];
            if (v == null) {
              _check(c.read<int>('notnull') == 0);
            } else {
              if (key.endsWith('_at')) {
                final date = DateTime.parse(v as String);
                _check(date.isUtc);
                v = date.millisecondsSinceEpoch;
              }
              _check(
                c.read<String>('type') == 'INTEGER' ? v is int : v is String,
              );
              final options = enums['$table.$key'];
              if (options != null) _check(options.any((e) => e.sqlValue == v));
              if (key == 'id' || key == 'name') {
                _check(v.toString().trim().isNotEmpty);
              }
              if (const {
                'hide_balances',
                'lock_enabled',
                'allow_negative',
                'include_in_total',
                'is_archived',
              }.contains(key)) {
                _check(v == 0 || v == 1);
              }
            }
            values.add(key == 'lock_enabled' ? settings.lockEnabled : v);
          }
          await db.customStatement(sql, values);
        }
      }
      if (doc['appSchemaVersion'] == 1) await db.backfillSnapshots();
      final all = {
        for (final p in await db.select(db.monthlyPlans).get()) p.id: p,
      };
      final applied = <String>{};
      for (final p in all.values) {
        if (p.closingReport != null) {
          final j = jsonDecode(p.closingReport!) as _Json;
          _check(
            p.status == 'closed' &&
                j['id'] == p.id &&
                j['version'] == 1 &&
                j['income'] == p.totalIncome &&
                j['end'] == p.periodEnd &&
                j['saved'] is int &&
                j['outside'] is int,
          );
          final decisions = j['decisions']! as _Json;
          final rows = (j['rows']! as List).cast<_Json>();
          for (final r in rows) {
            _check(
              r['id'] is String &&
                  r['name'] is String &&
                  r['rule'] is String &&
                  r['remaining'] ==
                      (r['target']! as int) +
                          (r['carry']! as int) +
                          (r['adjustment']! as int) -
                          (r['used']! as int),
            );
            Installment.decode(r['dues']! as String);
          }
          for (final e in decisions.entries) {
            final c = Carry.decode((e.value! as _Json)['spec']! as String)!;
            final row = rows.singleWhere((r) => r['id'] == e.key);
            _check(
              c.source == p.id &&
                  c.branch == e.key &&
                  c.basis.value == p.totalIncome &&
                  c.remaining.value == row['remaining'] &&
                  Installment.encode(c.dues) == row['dues'],
            );
          }
        }

        _check(p.rulesVersion >= 1 && p.rulesVersion <= 3);
        if (p.rulesVersion >= 2 && p.status != 'draft') {
          (await PlanRepository(db).book(p)).check();
        }
      }
      for (final l in await db.select(db.planBranchLimits).get()) {
        _check(l.sumItems == 0 || l.sumItems == 1);
        Installment.decode(l.schedule);
        final c = Carry.decode(l.carrySpec);
        if (c != null) {
          final old = all[c.source]!, next = all[l.planId]!;
          final end = DateTime.parse(old.periodEnd);
          final report = jsonDecode(old.closingReport!) as _Json;
          final choice = (report['decisions']! as _Json)[c.branch]! as _Json;
          _check(
            applied.add(l.carrySpec!) &&
                choice['spec'] == l.carrySpec &&
                planDate(DateTime(end.year, end.month, end.day + 1)) ==
                    next.periodStart &&
                l.carriedIn ==
                    (c.mode == CarryMode.funded ? c.remaining.value : 0),
          );
          if (report['next'] != null) {
            _check(report['next'] == next.id && choice['target'] == l.branchId);
          }
        }
      }
      for (final e in await db.select(db.entries).get()) {
        _check(
          e.itemExtra >= 0 &&
              (e.itemExtra == 0 ||
                  e.installment != null && e.itemExtra < -e.amount),
        );
        _check(
          e.installment == null || e.kind == 'purchase' && e.branchId != null,
        );
        final donors = decodeCoverage(e.coverage);
        _check(
          donors.isEmpty ||
              ((e.kind == 'purchase' || e.kind == 'fee') &&
                  e.branchId != null &&
                  donors.values.every((a) => a.value > 0) &&
                  sumMoney(donors.values).value <= -e.amount),
        );
      }
      _check((await db.select(db.settings).getSingle()).id == 1);
      _check((await db.customSelect('PRAGMA foreign_key_check').get()).isEmpty);
      for (final sql in _invalidRows) {
        _check((await db.customSelect(sql).get()).isEmpty);
      }
      await db.customStatement(
        'UPDATE containers SET cached_balance=COALESCE((SELECT SUM(amount) FROM entries WHERE container_id=containers.id AND deleted_at IS NULL),0)',
      );
      _check(
        (await db.integrityChecks()).values.every((v) => v == 0) &&
            await db.planLimitIssues() == 0,
      );
    });
  }

  static const _invalidRows = [
    """SELECT i.id FROM plan_incomes i JOIN entries e ON e.id=i.entry_id
    JOIN monthly_plans p ON p.id=i.plan_id JOIN containers c ON c.id=e.container_id
    WHERE c.currency!='EGP' OR date(e.occurred_at/1000,'unixepoch','localtime') NOT BETWEEN date(p.period_start,'-1 month') AND p.period_end""",
    'SELECT a.id FROM monthly_plans a JOIN monthly_plans b ON a.id<b.id AND a.period_start<=b.period_end AND b.period_start<=a.period_end',

    "SELECT id FROM plan_branch_limits WHERE alert_at_bp NOT BETWEEN 1 AND 10000 OR trim(icon)='' OR trim(color)='' OR (month_end_rule='move_to_savings' AND linked_container_id IS NULL)",

    "SELECT id FROM entries WHERE (kind IN ('purchase','transfer_out','fee') AND amount>=0) OR (kind IN ('income','transfer_in') AND amount<=0) OR (kind IN ('transfer_in','transfer_out') AND transfer_group_id IS NULL)",
    "SELECT transfer_group_id FROM entries WHERE deleted_at IS NULL AND transfer_group_id IS NOT NULL GROUP BY transfer_group_id HAVING SUM(kind='transfer_in')!=1 OR SUM(kind='transfer_out')!=1 OR SUM(CASE WHEN kind IN ('transfer_in','transfer_out') THEN amount ELSE 0 END)!=0 OR COUNT(DISTINCT CASE WHEN kind IN ('transfer_in','transfer_out') THEN container_id END)!=2",
    """SELECT p.id FROM plan_incomes p JOIN entries e ON e.id=p.entry_id
    LEFT JOIN reconciliations r ON e.reconciliation_id=r.id
    WHERE e.plan_income_id IS NOT p.id OR e.amount!=p.amount OR e.deleted_at IS NOT NULL
    OR e.amount<=0 OR e.kind NOT IN ('income','adjustment')
    OR (e.kind='adjustment' AND (r.id IS NULL OR r.container_id!=e.container_id
      OR r.difference!=p.amount OR e.branch_id IS NOT NULL))""",
    "SELECT id FROM branches WHERE alert_at_bp NOT BETWEEN 1 AND 10000 OR (limit_mode='percent' AND limit_value NOT BETWEEN 0 AND 10000)",
    'SELECT id FROM settings WHERE month_start_day NOT BETWEEN 1 AND 28',
    'SELECT id FROM monthly_plans WHERE date(period_start) IS NULL OR date(period_end) IS NULL OR period_end<period_start',
    'SELECT id FROM reconciliations WHERE actual_balance-expected_balance!=difference',
    'SELECT lower(trim(name)) FROM containers WHERE is_archived=0 GROUP BY lower(trim(name)) HAVING COUNT(*)>1',
  ];
}
