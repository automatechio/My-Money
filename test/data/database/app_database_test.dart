import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/database/indexes.dart';

void main() {
  late AppDatabase db;
  setUp(() {
    db = AppDatabase(
      NativeDatabase.memory(),
      clock: FixedAppClock(DateTime.utc(2026, 12, 6, 12)),
    );
  });
  tearDown(() async {
    await db.close();
  });
  test(
    'creates all schema tables, indexes and seeds with correct timestamp',
    () async {
      final tables = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'",
          )
          .get();
      expect(tables.map((row) => row.read<String>('name')).toSet(), {
        'containers',
        'entries',
        'reconciliations',
        'categories',
        'branches',
        'monthly_plans',
        'plan_branch_limits',
        'plan_incomes',
        'category_branch_map',
        'settings',
        'notification_events',
      });
      final indexes = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='index' AND name LIKE 'idx_%'",
          )
          .get();
      expect(indexes.length, 20);
      final expectedIndexes = databaseIndexes
          .map((sql) => RegExp(r'INDEX\s+(\w+)').firstMatch(sql)!.group(1))
          .toSet();
      expect(
        indexes.map((row) => row.read<String>('name')).toSet(),
        expectedIndexes,
      );
      expect((await db.select(db.categories).get()).length, 13);
      expect((await db.select(db.branches).get()).length, 8);
      expect((await db.select(db.categoryBranchMap).get()).length, 8);
      final mapped = await db
          .customSelect(
            'SELECT c.name AS category, b.name AS branch FROM category_branch_map m JOIN categories c ON c.id=m.category_id JOIN branches b ON b.id=m.branch_id',
          )
          .get();
      expect(
        {
          for (final row in mapped)
            row.read<String>('category'): row.read<String>('branch'),
        },
        {
          'Food & Groceries': 'Food',
          'Transport': 'Transport',
          'Bills & Utilities': 'Bills',
          'Subscriptions': 'Subscriptions',
          'Shopping': 'Spending',
          'Health': 'Spending',
          'Entertainment': 'Fun',
          'Fees & Charges': 'Spending',
        },
      );
      final settings = (await db.select(db.settings).get()).single;
      expect(settings.id, 1);
      expect(settings.themeMode, 'dark');
      expect(settings.updatedAt, DateTime.utc(2026, 12, 6, 12));
      expect(await db.integrityChecks(), {
        'balances': 0,
        'opening': 0,
        'transfers': 0,
      });
    },
  );
  test('enforces foreign keys and does not insert invalid entries', () async {
    await expectLater(
      db.customStatement(
        "INSERT INTO entries (id,container_id,kind,amount,title,occurred_at,created_at,updated_at) VALUES ('e','missing','income',100,'income',0,0,0)",
      ),
      throwsA(anything),
    );
    expect((await db.select(db.entries).get()), isEmpty);
    final foreignKeys = await db
        .customSelect('PRAGMA foreign_keys')
        .getSingle();
    expect(foreignKeys.read<int>('foreign_keys'), 1);
  });
  test('detects invalid opening and cached balance', () async {
    await db.customStatement(
      "INSERT INTO containers (id,name,icon,color,type,created_at,updated_at,cached_balance) VALUES ('c','wallet','wallet','#ffffff','cash',0,0,100)",
    );
    final problems = await db.integrityChecks();
    expect(problems['opening'], 1);
    expect(problems['balances'], 1);
  });
  test('SQLite supports window functions', () async {
    final row = await db
        .customSelect(
          'SELECT row_number() OVER (ORDER BY x) AS n FROM (SELECT 1 AS x)',
        )
        .getSingle();
    expect(row.read<int>('n'), 1);
    final version = await db
        .customSelect('SELECT sqlite_version() AS version')
        .getSingle();
    expect(version.read<String>('version'), isNotEmpty);
  });
  test('deferred circular references can be committed atomically', () async {
    await db.transaction(() async {
      await db.customStatement('PRAGMA defer_foreign_keys = ON');
      await db.customStatement(
        "INSERT INTO containers (id,name,icon,color,type,created_at,updated_at,cached_balance) VALUES ('c','Wallet','wallet','#ffffff','cash',0,0,100)",
      );
      await db.customStatement(
        "INSERT INTO entries (id,container_id,kind,amount,title,occurred_at,created_at,updated_at) VALUES ('open','c','opening',0,'Opening',0,0,0)",
      );
      await db.customStatement(
        "INSERT INTO monthly_plans (id,period_start,period_end,created_at,updated_at) VALUES ('p','2026-12-01','2026-12-31',0,0)",
      );
      await db.customStatement(
        "INSERT INTO entries (id,container_id,kind,amount,title,occurred_at,created_at,updated_at,plan_income_id) VALUES ('e','c','income',100,'Income',0,0,0,'pi')",
      );
      await db.customStatement(
        "INSERT INTO plan_incomes (id,plan_id,entry_id,amount,created_at) VALUES ('pi','p','e',100,0)",
      );
    });
    expect(await db.integrityChecks(), {
      'balances': 0,
      'opening': 0,
      'transfers': 0,
    });
  });
  test('reopening a file retains changes and does not reseed', () async {
    final dir = await Directory.systemTemp.createTemp('rasid-db-test-');
    final file = File('${dir.path}/data.sqlite');
    final first = AppDatabase(NativeDatabase(file));
    try {
      await first.customStatement(
        "UPDATE categories SET name = 'My category' WHERE name = 'Salary'",
      );
      final mode = await first.customSelect('PRAGMA journal_mode').getSingle();
      expect(mode.read<String>('journal_mode').toLowerCase(), 'wal');
      await first.close();
      final reopened = AppDatabase(NativeDatabase(file));
      try {
        expect((await reopened.select(reopened.categories).get()).length, 13);
        final rows = await reopened
            .customSelect(
              "SELECT name FROM categories WHERE name = 'My category'",
            )
            .get();
        expect(rows, hasLength(1));
      } finally {
        await reopened.close();
      }
    } finally {
      if (await dir.exists()) await dir.delete(recursive: true);
    }
  });
  test(
    'active plan integrity detects incorrect allocations and carry totals',
    () async {
      final branch =
          (await db
                  .customSelect("SELECT id FROM branches WHERE name='Food'")
                  .getSingle())
              .read<String>('id');
      await db.transaction(() async {
        await db.customStatement('PRAGMA defer_foreign_keys = ON');
        await db.customStatement(
          "INSERT INTO containers (id,name,icon,color,type,created_at,updated_at,cached_balance) VALUES ('c','Wallet','wallet','#ffffff','cash',0,0,100)",
        );
        await db.customStatement(
          "INSERT INTO entries (id,container_id,kind,amount,title,occurred_at,created_at,updated_at) VALUES ('open','c','opening',0,'Opening',0,0,0)",
        );
        await db.customStatement(
          "INSERT INTO monthly_plans (id,period_start,period_end,status,total_income,created_at,updated_at) VALUES ('p','2026-12-01','2026-12-31','active',100,0,0)",
        );
        await db.customStatement(
          "INSERT INTO entries (id,container_id,kind,amount,title,occurred_at,created_at,updated_at,plan_income_id) VALUES ('e','c','income',100,'Income',0,0,0,'pi')",
        );
        await db.customStatement(
          "INSERT INTO plan_incomes (id,plan_id,entry_id,amount,created_at) VALUES ('pi','p','e',100,0)",
        );
        await db.customStatement(
          "INSERT INTO plan_branch_limits (id,plan_id,branch_id,limit_mode,limit_value,computed_limit,carried_in,effective_limit,created_at,updated_at) VALUES ('l','p',?,'percent',2500,25,10,35,0,0)",
          [branch],
        );
      });
      expect(await db.planLimitIssues(), 0);
      await db.customStatement(
        "UPDATE plan_branch_limits SET computed_limit = 26, effective_limit = 36 WHERE id='l'",
      );
      expect(await db.planLimitIssues(), 1);
      await db.customStatement(
        "UPDATE plan_branch_limits SET computed_limit = 25, effective_limit = 99 WHERE id='l'",
      );
      expect(await db.planLimitIssues(), 1);
    },
  );
}
