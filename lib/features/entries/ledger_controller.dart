import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/application/providers/container_repository_provider.dart';
import 'package:rasid/application/providers/entry_repository_provider.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/repositories/activity_repository.dart';
import 'package:rasid/domain/repositories/container_repository.dart';

final ledgerProvider = StreamProvider.autoDispose
    .family<List<ActivityItem>, ActivityQuery>(
      (ref, q) => ActivityRepository(ref.watch(appDatabaseProvider)).watch(q),
    );
final unclassifiedProvider = StreamProvider.autoDispose
    .family<List<ActivityItem>, ActivityQuery>(
      (ref, q) =>
          ActivityRepository(ref.watch(appDatabaseProvider))
              .watch(q, unclassified: true),
    );
final detailProvider = StreamProvider.autoDispose.family<ActivityItem?, String>(
  (ref, id) =>
      ActivityRepository(ref.watch(appDatabaseProvider))
          .watch(recent, id: id)
          .map((items) => items.firstOrNull),
);
final walletProvider = StreamProvider.autoDispose
    .family<MoneyContainer?, String>(
      (ref, id) => ref.watch(containerRepositoryProvider).watchOne(id),
    );
final archivedProvider = StreamProvider.autoDispose((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.containers)..where((c) => c.isArchived.equals(1)))
      .watch()
      .map((rows) => {for (final r in rows) r.id: r.name});
});
final ledgerActions = Provider((ref) => LedgerActions(ref));

class LedgerActions {
  const LedgerActions(this.ref);
  final Ref ref;
  Future<bool> remove(String id) async =>
      await ref.read(entryRepositoryProvider).softDelete(id) is Success<void>;
  Future<bool> undo(String id) async =>
      await ref.read(entryRepositoryProvider).restore(id) is Success<void>;
  Future<bool> archive(String id, {required bool retain}) async =>
      await ref
              .read(containerRepositoryProvider)
              .archive(
                id,
                decision: retain
                    ? ArchiveDecision.retainBalance
                    : ArchiveDecision.requireZero,
              )
          is Success<void>;
  Future<bool> restore(String id) async =>
      await ref.read(containerRepositoryProvider).restore(id) is Success<void>;
}

class LedgerSearch {
  Timer? _timer;
  void debounce(String value, void Function(String) apply) {
    _timer?.cancel();
    _timer = Timer(
      const Duration(milliseconds: 250),
      () => apply(value.trim()),
    );
  }

  void dispose() => _timer?.cancel();
}
