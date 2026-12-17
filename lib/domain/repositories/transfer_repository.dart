import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';

final class TransferDraft {
  const TransferDraft({
    required this.from,
    required this.to,
    required this.amount,
    required this.date,
    this.fee = Money.zero,
    this.note,
    this.savingsId,
    this.feeBranch,
    this.revision,
    this.coverage = const {},
  });
  final String from, to;
  final Money amount, fee;
  final DateTime date;
  final String? note, savingsId, feeBranch, revision;
  final Map<String, Money> coverage;
}

abstract interface class TransferRepository {
  Future<Result<String>> create(
    TransferDraft draft, {
    bool archiveSource = false,
  });
  Future<Result<String>> edit(String id, TransferDraft draft);
  Future<Result<String>> softDelete(String id);
  Future<Result<String>> restore(String id);
  Future<Result<TransferDraft>> load(String id);
  Stream<Map<String, String>> savingsFor(String id);
}
