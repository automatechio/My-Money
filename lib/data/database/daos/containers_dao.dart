import 'package:drift/drift.dart';
import 'package:rasid/data/database/app_database.dart';

/// Queries for containers and their opening entries; business rules live in the repository.
final class ContainersDao {
  const ContainersDao(this.db);
  final AppDatabase db;
  Stream<List<ContainerRecord>> watchActive() =>
      (db.select(db.containers)
            ..where((c) => c.isArchived.equals(0))
            ..orderBy([
              (c) => OrderingTerm.asc(c.sortOrder),
              (c) => OrderingTerm.asc(c.id),
            ]))
          .watch();
  Stream<ContainerRecord?> watchOne(String id) => (db.select(
    db.containers,
  )..where((c) => c.id.equals(id))).watchSingleOrNull();
  Future<ContainerRecord?> find(String id) => (db.select(
    db.containers,
  )..where((c) => c.id.equals(id))).getSingleOrNull();
  Future<List<ContainerRecord>> active() =>
      (db.select(db.containers)..where((c) => c.isArchived.equals(0))).get();
  Future<List<EntryRecord>> openingEntries(String id) =>
      (db.select(db.entries)..where(
            (e) =>
                e.containerId.equals(id) &
                e.kind.equals('opening') &
                e.deletedAt.isNull(),
          ))
          .get();
  Future<void> insertContainer(ContainersCompanion row) =>
      db.into(db.containers).insert(row);
  Future<void> insertOpening(EntriesCompanion row) =>
      db.into(db.entries).insert(row);
  Future<int> updateContainer(String id, ContainersCompanion row) =>
      (db.update(db.containers)..where((c) => c.id.equals(id))).write(row);
  Future<int> updateEntry(String id, EntriesCompanion row) =>
      (db.update(db.entries)..where((e) => e.id.equals(id))).write(row);
  Future<int> balance(String id) async =>
      (await db
              .customSelect(
                'SELECT COALESCE(SUM(amount), 0) AS total FROM entries WHERE container_id = ? AND deleted_at IS NULL',
                variables: [Variable.withString(id)],
                readsFrom: {db.entries},
              )
              .getSingle())
          .read<int>('total');
  Stream<Map<String, int>> watchNetWorth() => db
      .customSelect(
        'SELECT currency, COALESCE(SUM(cached_balance), 0) AS total FROM containers WHERE is_archived = 0 AND include_in_total = 1 GROUP BY currency',
        readsFrom: {db.containers},
      )
      .watch()
      .map(
        (rows) => {
          for (final row in rows)
            row.read<String>('currency'): row.read<int>('total'),
        },
      );
}
