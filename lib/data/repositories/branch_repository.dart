import 'package:drift/drift.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/domain/enums/database_enums.dart';

final class PlanAbort implements Exception {
  const PlanAbort(this.failure);
  final AppFailure failure;
}

abstract class PlanStore {
  const PlanStore(this.db);
  final AppDatabase db;
  DateTime get now => db.clock.nowUtc();
  Future<Result<T>> write<T>(Future<T> Function() action) async {
    try {
      return Success(await db.transaction(action));
    } on PlanAbort catch (e) {
      return FailureResult(e.failure);
    } on RangeError {
      return const FailureResult(ValidationFailure());
    } on Exception {
      return const FailureResult(StorageFailure());
    }
  }

  void require(bool valid, [AppFailure failure = const ValidationFailure()]) {
    if (!valid) throw PlanAbort(failure);
  }
}

class BranchRepository extends PlanStore {
  const BranchRepository(super.db);
  Stream<List<BranchRecord>> watch({bool archived = false}) =>
      (db.select(db.branches)
            ..where((b) => b.isArchived.equals(archived ? 1 : 0))
            ..orderBy([(b) => OrderingTerm.asc(b.sortOrder)]))
          .watch();
  Future<BranchRecord> _find(String id) async {
    final row = await (db.select(
      db.branches,
    )..where((b) => b.id.equals(id))).getSingleOrNull();
    if (row == null) throw const PlanAbort(NotFoundFailure());
    return row;
  }

  Future<void> _validate(String name, String? id, String? linked) async {
    require(name.trim().isNotEmpty && name.trim().length <= 25);
    final rows = await (db.select(
      db.branches,
    )..where((b) => b.isArchived.equals(0))).get();
    require(
      !rows.any(
        (r) =>
            r.id != id &&
            r.name.trim().toLowerCase() == name.trim().toLowerCase(),
      ),
      const ConflictFailure(),
    );
    if (linked != null) {
      require(
        await (db.select(db.containers)
                  ..where((c) => c.id.equals(linked) & c.isArchived.equals(0)))
                .getSingleOrNull() !=
            null,
      );
    }
  }

  Future<Result<String>> save({
    String? id,
    required String name,
    required String icon,
    required String color,
    required BranchKind kind,
    required LimitMode mode,
    required int? value,
    String? linked,
    MonthEndRule rule = MonthEndRule.reset,
    int alertAtBp = 8000,
  }) => write(() async {
    await _validate(name, id, linked);
    require(
      alertAtBp >= 1 &&
          alertAtBp <= 10000 &&
          icon.isNotEmpty &&
          color.isNotEmpty,
    );
    require(rule != MonthEndRule.moveToSavings || linked != null);
    require(
      mode == LimitMode.remainder
          ? value == null
          : value != null &&
                value >= 0 &&
                (mode != LimitMode.percent || value <= 10000),
    );
    final old = id == null ? null : await _find(id);
    final key = id ?? db.ids.next();
    final order =
        old?.sortOrder ??
        await db
            .customSelect(
              'SELECT COALESCE(MAX(sort_order),-1)+1 AS n FROM branches',
            )
            .map((r) => r.read<int>('n'))
            .getSingle();
    final row = BranchesCompanion.insert(
      id: key,
      name: name.trim(),
      icon: icon,
      color: color,
      kind: kind.sqlValue,
      limitMode: mode.sqlValue,
      limitValue: Value(value),
      linkedContainerId: Value(linked),
      monthEndRule: Value(rule.sqlValue),
      alertAtBp: Value(alertAtBp),
      sortOrder: Value(order),
      createdAt: old?.createdAt ?? now,
      updatedAt: now,
    );
    if (old == null) {
      await db.into(db.branches).insert(row);
    } else {
      await (db.update(db.branches)..where((b) => b.id.equals(key))).write(row);
    }
    return key;
  });
  Future<Result<void>> rename(String id, String name) => write(() async {
    final row = await _find(id);
    await _validate(name, id, row.linkedContainerId);
    await (db.update(db.branches)..where((b) => b.id.equals(id))).write(
      BranchesCompanion(name: Value(name.trim()), updatedAt: Value(now)),
    );
  });
  Future<Result<void>> archive(String id, {bool archived = true}) =>
      write(() async {
        final row = await _find(id);
        if (!archived) await _validate(row.name, id, row.linkedContainerId);
        await (db.update(db.branches)..where((b) => b.id.equals(id))).write(
          BranchesCompanion(
            isArchived: Value(archived ? 1 : 0),
            updatedAt: Value(now),
          ),
        );
      });
  Future<Result<void>> restore(String id) => archive(id, archived: false);
  Future<Result<void>> reorder(List<String> ids) => write(() async {
    final active = await (db.select(
      db.branches,
    )..where((b) => b.isArchived.equals(0))).get();
    require(
      ids.length == active.length &&
          ids.toSet().containsAll(active.map((r) => r.id)),
    );
    for (final (index, id) in ids.indexed) {
      await (db.update(db.branches)..where((b) => b.id.equals(id))).write(
        BranchesCompanion(sortOrder: Value(index), updatedAt: Value(now)),
      );
    }
  });
  Stream<List<CategoryRecord>> categories() =>
      (db.select(db.categories)..where((c) => c.isArchived.equals(0))).watch();
  Stream<Map<String, String>> mappings() => db
      .customSelect(
        'SELECT m.category_id, m.branch_id FROM category_branch_map m JOIN branches b ON b.id=m.branch_id WHERE b.is_archived=0',
        readsFrom: {db.branches, db.categoryBranchMap},
      )
      .watch()
      .map(
        (rows) => {
          for (final row in rows)
            row.read<String>('category_id'): row.read<String>('branch_id'),
        },
      );
  Future<Result<void>> mapCategory(String category, String? branch) =>
      write(() async {
        require(
          await (db.select(db.categories)..where(
                    (c) => c.id.equals(category) & c.isArchived.equals(0),
                  ))
                  .getSingleOrNull() !=
              null,
        );
        if (branch == null) {
          await (db.delete(
            db.categoryBranchMap,
          )..where((m) => m.categoryId.equals(category))).go();
          return;
        }
        require((await _find(branch)).isArchived == 0);
        await db
            .into(db.categoryBranchMap)
            .insertOnConflictUpdate(
              CategoryBranchMapCompanion.insert(
                categoryId: category,
                branchId: branch,
                updatedAt: now,
              ),
            );
      });
}
