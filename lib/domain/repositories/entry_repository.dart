import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/domain/enums/database_enums.dart';

/// Editable entry data. The user supplies a positive amount.
final class EntryDraft {
  const EntryDraft({
    required this.containerId,
    required this.amount,
    required this.title,
    required this.occurredAt,
    this.categoryId,
    this.branchId,
    this.coverage = const {},
    this.installment,
    this.requestId,
    this.revision,
    this.increase = Money.zero,
    this.note,
  });
  final Map<String, Money> coverage;
  final String? installment, requestId, revision;
  final Money increase;
  final String containerId, title;
  final Money amount;
  final DateTime occurredAt;
  final String? categoryId, branchId, note;
}

/// A signed ledger entry as stored, including soft-deletion metadata.
final class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.containerId,
    required this.kind,
    required this.amount,
    required this.title,
    required this.occurredAt,
    required this.createdAt,
    required this.updatedAt,
    this.categoryId,
    this.branchId,
    this.note,
    this.deletedAt,
    this.transferGroupId,
    this.planIncomeId,
    this.reconciliationId,
    this.attachmentPath,
  });
  final String id, containerId, title;
  final EntryKind kind;
  final Money amount;
  final DateTime occurredAt, createdAt, updatedAt;
  final DateTime? deletedAt;
  final String? categoryId,
      branchId,
      note,
      transferGroupId,
      planIncomeId,
      reconciliationId,
      attachmentPath;
}

/// One log row and the balance immediately after it.
final class EntryLogRow {
  const EntryLogRow({required this.entry, required this.runningBalance});
  final LedgerEntry entry;
  final Money runningBalance;
}

/// Writes entries atomically with all affected container balance caches.
abstract interface class EntryRepository {
  Future<Result<LedgerEntry>> recordPurchase(EntryDraft draft);
  Future<Result<LedgerEntry>> recordIncome(EntryDraft draft);
  Future<Result<LedgerEntry>> edit(String id, EntryDraft draft);
  Future<Result<void>> softDelete(String id);
  Future<Result<void>> restore(String id);
  Stream<List<EntryLogRow>> watchContainerPage(
    String containerId, {
    int page = 0,
  });
}
