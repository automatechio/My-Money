import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/application/providers/container_repository_provider.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/daos/settings_dao.dart';
import 'package:rasid/data/repositories/drift_reconciliation_repository.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';
import 'package:rasid/domain/repositories/reconciliation_repository.dart';

final reminderDaysProvider = StreamProvider<int>(
  (ref) =>
      SettingsDao(ref.watch(appDatabaseProvider))
          .watch()
          .map((r) => r.rebalanceReminderDays),
);
final checkRepositoryProvider = Provider<ReconciliationRepository>(
  (ref) => DriftReconciliationRepository(ref.watch(appDatabaseProvider)),
);
final checkHistoryProvider = StreamProvider.autoDispose
    .family<List<BalanceCheck>, String>(
      (ref, id) => ref.watch(checkRepositoryProvider).history(id),
    );
final checkWalletProvider = StreamProvider.autoDispose
    .family<MoneyContainer?, String>(
      (ref, id) => ref.watch(containerRepositoryProvider).watchOne(id),
    );
final rebalanceProvider =
    AsyncNotifierProvider.autoDispose<RebalanceController, void>(
      RebalanceController.new,
    );

class RebalanceController extends AsyncNotifier<void> {
  @override
  void build() {}
  Future<Result<void>> save(
    String id,
    Money actual,
    ReconciliationReason reason, {
    String? note,
    EntryDraft? purchase,
    String? incomePlan,
    Money? expectedBalance,
  }) async {
    if (state.isLoading) return const FailureResult(ConflictFailure());
    state = const AsyncLoading();
    try {
      return await ref
          .read(checkRepositoryProvider)
          .reconcile(
            id,
            actual,
            reason,
            incomePlan: incomePlan,
            expectedBalance: expectedBalance,
            note: note,
            purchase: purchase,
          );
    } finally {
      if (ref.mounted) state = const AsyncData(null);
    }
  }
}

Money? checkDifference(Money actual, Money expected) {
  try {
    return actual - expected;
  } on RangeError {
    return null;
  }
}
