import 'package:drift/drift.dart';
import 'package:rasid/core/constants/app_constants.dart';
import 'package:rasid/data/database/app_database.dart';

/// Entry queries. The window is calculated before LIMIT and OFFSET.
final class EntriesDao {
  const EntriesDao(this.db);
  final AppDatabase db;

  Future<EntryRecord?> findIncludingDeleted(String id) => (db.select(
    db.entries,
  )..where((entry) => entry.id.equals(id))).getSingleOrNull();

  Future<bool> hasPlanLink(String entryId) async => (await (db.select(
    db.planIncomes,
  )..where((income) => income.entryId.equals(entryId))).get()).isNotEmpty;

  Future<void> insert(EntriesCompanion entry) =>
      db.into(db.entries).insert(entry);
  Future<int> update(String id, EntriesCompanion entry) =>
      (db.update(db.entries)..where((row) => row.id.equals(id))).write(entry);

  Stream<List<(EntryRecord, int)>> watchContainerPage(
    String containerId,
    int page,
  ) {
    if (page < 0 ||
        page > 9223372036854775807 ~/ AppConstants.defaultPageSize) {
      throw ArgumentError.value(page, 'page');
    }
    return db
        .customSelect(
          'SELECT e.*, SUM(e.amount) OVER (PARTITION BY e.container_id ORDER BY e.occurred_at ASC, e.id ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_balance '
          'FROM entries e WHERE e.container_id = ? AND e.deleted_at IS NULL '
          'ORDER BY e.occurred_at DESC, e.id DESC LIMIT ? OFFSET ?',
          variables: [
            Variable.withString(containerId),
            Variable.withInt(AppConstants.defaultPageSize),
            Variable.withInt(page * AppConstants.defaultPageSize),
          ],
          readsFrom: {db.entries},
        )
        .watch()
        .map(
          (rows) => rows
              .map(
                (row) => (
                  db.entries.map(row.data),
                  row.read<int>('running_balance'),
                ),
              )
              .toList(growable: false),
        );
  }
}
