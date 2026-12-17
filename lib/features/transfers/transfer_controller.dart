import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/formatting/money_formatter.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/strings/transfer_strings.dart';
import 'package:rasid/data/repositories/drift_transfer_repository.dart';
import 'package:rasid/domain/repositories/transfer_repository.dart';

final transferRepositoryProvider = Provider<TransferRepository>(
  (ref) => DriftTransferRepository(ref.watch(appDatabaseProvider)),
);
final savingsProvider = StreamProvider.autoDispose
    .family<Map<String, String>, String>(
      (ref, id) => ref.watch(transferRepositoryProvider).savingsFor(id),
    );
final transferDraftProvider = FutureProvider.autoDispose
    .family<Result<TransferDraft>, String>(
      (ref, id) => ref.watch(transferRepositoryProvider).load(id),
    );
final transferControllerProvider =
    AsyncNotifierProvider.autoDispose<TransferController, void>(
      TransferController.new,
    );

class TransferController extends AsyncNotifier<void> {
  @override
  void build() {}
  Future<AppFailure?> submit(
    TransferDraft draft, {
    String? groupId,
    bool archive = false,
    bool delete = false,
  }) async {
    if (state.isLoading) return const ConflictFailure();
    state = const AsyncLoading();
    final repo = ref.read(transferRepositoryProvider);
    try {
      final result = groupId == null
          ? await repo.create(draft, archiveSource: archive)
          : delete
          ? await repo.softDelete(groupId)
          : await repo.edit(groupId, draft);
      return result is FailureResult<String> ? result.failure : null;
    } on Exception {
      return const StorageFailure();
    } finally {
      if (ref.mounted) state = const AsyncData(null);
    }
  }
}

String transferError(AppFailure failure, String currency) => switch (failure) {
  InvalidTransferFailure(:final reason) => switch (reason) {
    InvalidTransferReason.sameContainer => TransferStrings.same.tr,
    InvalidTransferReason.nonPositiveAmount => TransferStrings.positive.tr,
    InvalidTransferReason.negativeFee => TransferStrings.invalidFee.tr,
  },
  InsufficientFundsFailure(:final containerName, :final available) =>
    '$containerName ${TransferStrings.onlyHas.tr} ${MoneyFormatter().format(available, currencyCode: currency)}',
  _ => TransferStrings.failed.tr,
};
