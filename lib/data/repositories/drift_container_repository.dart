import 'package:drift/drift.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/ids/id_generator.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/database/daos/containers_dao.dart';
import 'package:rasid/data/repositories/balance_cache.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';

/// Drift implementation. Each write validates current state inside one transaction.
final class DriftContainerRepository implements ContainerRepository {
  DriftContainerRepository(
    this.db, {
    this.clock = const SystemAppClock(),
    this.ids = const UuidIdGenerator(),
  }) : dao = ContainersDao(db);
  final AppDatabase db;
  final ContainersDao dao;
  final AppClock clock;
  final IdGenerator ids;

  @override
  Stream<List<MoneyContainer>> watchActive() =>
      dao.watchActive().map((rows) => rows.map(_map).toList(growable: false));
  @override
  Stream<MoneyContainer?> watchOne(String id) =>
      dao.watchOne(id).map((row) => row == null ? null : _map(row));
  @override
  Stream<Map<String, Money>> watchNetWorth() => dao.watchNetWorth().map(
    (totals) => totals.map(
      (currency, amount) => MapEntry(currency, Money.piastres(amount)),
    ),
  );

  bool _valid(ContainerDetails d) =>
      d.name.trim().isNotEmpty &&
      d.name.trim().length <= 30 &&
      d.icon.trim().isNotEmpty &&
      d.color.trim().isNotEmpty &&
      RegExp(r'^[A-Z]{3}$').hasMatch(d.currency) &&
      (d.description == null || d.description!.length <= 200);

  Future<void> _unique(String name, {String? exceptId}) async {
    final normalized = name.trim().toLowerCase();
    if ((await dao.active()).any(
      (row) =>
          row.id != exceptId && row.name.trim().toLowerCase() == normalized,
    )) {
      throw const _Abort(DuplicateContainerNameFailure());
    }
  }

  Future<ContainerRecord> _required(String id) async {
    final row = await dao.find(id);
    if (row == null) throw const _Abort(NotFoundFailure());
    return row;
  }

  Future<Result<T>> _write<T>(Future<T> Function() operation) async {
    try {
      return Success(await db.transaction(operation));
    } on _Abort catch (abort) {
      return FailureResult(abort.failure);
    } on RangeError {
      return const FailureResult(ValidationFailure());
    } on Exception {
      return const FailureResult(StorageFailure());
    }
  }

  @override
  Future<Result<MoneyContainer>> create(
    ContainerDetails details,
    Money opening,
  ) => _write(() async {
    if (!_valid(details) || (!details.allowNegative && opening.isNegative)) {
      throw const _Abort(ValidationFailure());
    }
    await _unique(details.name);
    final active = await dao.active();
    var sortOrder = 0;
    for (final row in active) {
      if (row.sortOrder >= sortOrder) {
        if (row.sortOrder == 9223372036854775807) {
          throw const _Abort(ValidationFailure());
        }
        sortOrder = row.sortOrder + 1;
      }
    }
    final id = ids.next();
    final now = clock.nowUtc();
    await dao.insertContainer(
      ContainersCompanion.insert(
        id: id,
        name: details.name.trim(),
        icon: details.icon,
        color: details.color,
        type: details.type.sqlValue,
        description: Value(details.description),
        currency: Value(details.currency),
        allowNegative: Value(details.allowNegative ? 1 : 0),
        includeInTotal: Value(details.includeInTotal ? 1 : 0),
        sortOrder: Value(sortOrder),
        createdAt: now,
        updatedAt: now,
      ),
    );
    await dao.insertOpening(
      EntriesCompanion.insert(
        id: ids.next(),
        containerId: id,
        kind: EntryKind.opening.sqlValue,
        amount: opening.value,
        title: AppStrings.openingBalance,
        occurredAt: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await BalanceCache(dao).recompute(id, now);
    return _map(await _required(id));
  });

  @override
  Future<Result<MoneyContainer>> edit(String id, ContainerDetails details) =>
      _write(() async {
        if (!_valid(details)) throw const _Abort(ValidationFailure());
        final current = await _required(id);
        if (current.isArchived == 0) await _unique(details.name, exceptId: id);
        if (!details.allowNegative && (await dao.balance(id)) < 0) {
          throw const _Abort(ValidationFailure());
        }
        await dao.updateContainer(
          id,
          ContainersCompanion(
            name: Value(details.name.trim()),
            icon: Value(details.icon),
            color: Value(details.color),
            type: Value(details.type.sqlValue),
            description: Value(details.description),
            currency: Value(details.currency),
            allowNegative: Value(details.allowNegative ? 1 : 0),
            includeInTotal: Value(details.includeInTotal ? 1 : 0),
            updatedAt: Value(clock.nowUtc()),
          ),
        );
        return _map(await _required(id));
      });

  @override
  Future<Result<Money>> getOpeningAmount(String id) => _write(() async {
    await _required(id);
    final entries = await dao.openingEntries(id);
    if (entries.length != 1) throw const _Abort(MissingOpeningEntryFailure());
    return Money.piastres(entries.single.amount);
  });

  @override
  Future<Result<MoneyContainer>> editWithOpening(
    String id,
    ContainerDetails details,
    Money opening,
  ) => _write(() async {
    if (!_valid(details)) throw const _Abort(ValidationFailure());
    final current = await _required(id);
    final entries = await dao.openingEntries(id);
    if (entries.length != 1) throw const _Abort(MissingOpeningEntryFailure());
    final original = entries.single;
    if (current.isArchived != 0 && opening.value != original.amount) {
      throw const _Abort(ArchivedContainerFailure());
    }
    if (current.isArchived == 0) await _unique(details.name, exceptId: id);
    final newBalance =
        BigInt.from(await dao.balance(id)) -
        BigInt.from(original.amount) +
        BigInt.from(opening.value);
    if (!newBalance.isValidInt ||
        (!details.allowNegative &&
            (opening.isNegative || newBalance.isNegative))) {
      throw const _Abort(ValidationFailure());
    }
    final now = clock.nowUtc();
    await dao.updateContainer(
      id,
      ContainersCompanion(
        name: Value(details.name.trim()),
        icon: Value(details.icon),
        color: Value(details.color),
        type: Value(details.type.sqlValue),
        description: Value(details.description),
        currency: Value(details.currency),
        allowNegative: Value(details.allowNegative ? 1 : 0),
        includeInTotal: Value(details.includeInTotal ? 1 : 0),
        updatedAt: Value(now),
      ),
    );
    if (opening.value != original.amount) {
      await dao.updateEntry(
        original.id,
        EntriesCompanion(amount: Value(opening.value), updatedAt: Value(now)),
      );
      await BalanceCache(dao).recompute(id, now);
    }
    return _map(await _required(id));
  });

  @override
  Future<Result<MoneyContainer>> changeOpeningAmount(
    String id,
    Money opening,
  ) => _write(() async {
    final container = await _required(id);
    if (container.isArchived != 0) {
      throw const _Abort(ArchivedContainerFailure());
    }
    final entries = await dao.openingEntries(id);
    if (entries.length != 1) throw const _Abort(MissingOpeningEntryFailure());
    final newBalance =
        BigInt.from(await dao.balance(id)) -
        BigInt.from(entries.single.amount) +
        BigInt.from(opening.value);
    if (!newBalance.isValidInt ||
        (container.allowNegative == 0 &&
            (opening.isNegative || newBalance.isNegative))) {
      throw const _Abort(ValidationFailure());
    }
    final now = clock.nowUtc();
    await dao.updateEntry(
      entries.single.id,
      EntriesCompanion(amount: Value(opening.value), updatedAt: Value(now)),
    );
    await BalanceCache(dao).recompute(id, now);
    return _map(await _required(id));
  });

  @override
  Future<Result<void>> reorder(List<String> activeIds) => _write(() async {
    final rows = await dao.active();
    final supplied = activeIds.toSet();
    if (supplied.length != activeIds.length ||
        supplied.length != rows.length ||
        !rows.every((row) => supplied.contains(row.id))) {
      throw const _Abort(ValidationFailure());
    }
    final now = clock.nowUtc();
    for (final (index, id) in activeIds.indexed) {
      await dao.updateContainer(
        id,
        ContainersCompanion(sortOrder: Value(index), updatedAt: Value(now)),
      );
    }
  });

  @override
  Future<Result<void>> archive(
    String id, {
    ArchiveDecision decision = ArchiveDecision.requireZero,
  }) => _write(() async {
    final row = await _required(id);
    if (row.isArchived != 0) return;
    if (decision == ArchiveDecision.requireZero && await dao.balance(id) != 0) {
      throw const _Abort(ConflictFailure());
    }
    final now = clock.nowUtc();
    await dao.updateContainer(
      id,
      ContainersCompanion(
        isArchived: const Value(1),
        archivedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  });

  @override
  Future<Result<void>> restore(String id) => _write(() async {
    final row = await _required(id);
    if (row.isArchived == 0) return;
    await _unique(row.name, exceptId: id);
    await dao.updateContainer(
      id,
      ContainersCompanion(
        isArchived: const Value(0),
        archivedAt: const Value(null),
        updatedAt: Value(clock.nowUtc()),
      ),
    );
  });

  MoneyContainer _map(ContainerRecord row) => MoneyContainer(
    id: row.id,
    details: ContainerDetails(
      name: row.name,
      icon: row.icon,
      color: row.color,
      type: ContainerType.values.firstWhere(
        (type) => type.sqlValue == row.type,
      ),
      description: row.description,
      currency: row.currency,
      allowNegative: row.allowNegative != 0,
      includeInTotal: row.includeInTotal != 0,
    ),
    balance: Money.piastres(row.cachedBalance),
    sortOrder: row.sortOrder,
    archived: row.isArchived != 0,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    archivedAt: row.archivedAt,
    lastReconciledAt: row.lastReconciledAt,
  );
}

final class _Abort implements Exception {
  const _Abort(this.failure);
  final AppFailure failure;
}
