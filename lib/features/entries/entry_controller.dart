import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/application/providers/entry_repository_provider.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';

final entryClockProvider = Provider<AppClock>((ref) => const SystemAppClock());
typedef EntryOption = ({String name, String direction, String? branch});
final categoriesProvider = StreamProvider.autoDispose((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db
      .customSelect(
        'SELECT c.*, b.id AS suggested FROM categories c LEFT JOIN category_branch_map m ON m.category_id=c.id LEFT JOIN branches b ON b.id=m.branch_id AND b.is_archived=0 WHERE c.is_archived=0 ORDER BY c.sort_order',
        readsFrom: {db.categories, db.categoryBranchMap, db.branches},
      )
      .watch()
      .map(
        (rows) => {
          for (final r in rows)
            r.read<String>('id'): (
              name: r.read<String>('name'),
              direction: r.read<String>('direction'),
              branch: r.readNullable<String>('suggested'),
            ),
        },
      );
});
final entrySaveProvider = AsyncNotifierProvider.autoDispose<EntrySaver, void>(
  EntrySaver.new,
);

class EntrySaver extends AsyncNotifier<void> {
  @override
  void build() {}
  Future<AppFailure?> save(
    EntryDraft draft, {
    required bool income,
    String? editId,
    Future<Result<void>> Function(EntryDraft)? custom,
  }) async {
    if (state.isLoading) return const ConflictFailure();
    state = const AsyncLoading();
    try {
      final repo = ref.read(entryRepositoryProvider);
      if (custom != null) {
        final result = await custom(draft);
        return result is FailureResult<void> ? result.failure : null;
      }
      final result = await (editId != null
          ? repo.edit(editId, draft)
          : income
          ? repo.recordIncome(draft)
          : repo.recordPurchase(draft));
      return result is FailureResult<LedgerEntry> ? result.failure : null;
    } on Exception {
      return const StorageFailure();
    } finally {
      if (ref.mounted) state = const AsyncData(null);
    }
  }
}

/// An explicit choice, including None, overrides a category default for one entry.
String? resolveBranch({
  required String? branch,
  required bool manual,
  required String? initial,
  required String? suggestion,
  required Iterable<String> available,
}) {
  if (manual &&
      (branch == null || available.contains(branch) || branch == initial)) {
    return branch;
  }
  return available.contains(suggestion) ? suggestion : null;
}
