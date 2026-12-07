import 'package:drift/drift.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/database/daos/containers_dao.dart';

/// The single balance-cache writer. Call only inside a transaction that changed entries.
final class BalanceCache {
  const BalanceCache(this.dao);
  final ContainersDao dao;

  Future<void> recompute(String containerId, DateTime updatedAt) async {
    final total = await dao.balance(containerId);
    await dao.updateContainer(
      containerId,
      ContainersCompanion(
        cachedBalance: Value(total),
        updatedAt: Value(updatedAt),
      ),
    );
  }
}
