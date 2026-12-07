import 'package:rasid/core/constants/app_constants.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/domain/enums/database_enums.dart';

/// Editable container details. Opening money is supplied separately.
final class ContainerDetails {
  const ContainerDetails({
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
    this.description,
    this.currency = AppConstants.defaultCurrency,
    this.allowNegative = false,
    this.includeInTotal = true,
  });
  final String name, icon, color, currency;
  final ContainerType type;
  final String? description;
  final bool allowNegative, includeInTotal;
}

/// A real location and its ledger-derived cached balance.
final class MoneyContainer {
  const MoneyContainer({
    required this.id,
    required this.details,
    required this.balance,
    required this.sortOrder,
    required this.archived,
    required this.createdAt,
    required this.updatedAt,
    this.archivedAt,
    this.lastReconciledAt,
  });
  final String id;
  final ContainerDetails details;
  final Money balance;
  final int sortOrder;
  final bool archived;
  final DateTime createdAt, updatedAt;
  final DateTime? archivedAt, lastReconciledAt;
}

/// A nonzero balance may be retained only after the caller explicitly chooses it.
enum ArchiveDecision { requireZero, retainBalance }

/// Container operations preserve ledger and cache integrity in database transactions.
abstract interface class ContainerRepository {
  Stream<List<MoneyContainer>> watchActive();
  Stream<MoneyContainer?> watchOne(String id);
  Stream<Map<String, Money>> watchNetWorth();
  Future<Result<MoneyContainer>> create(
    ContainerDetails details,
    Money opening,
  );
  Future<Result<MoneyContainer>> edit(String id, ContainerDetails details);

  /// Reads the ledger opening entry, which can differ from the current balance.
  Future<Result<Money>> getOpeningAmount(String id);

  /// Saves metadata and opening amount together in a single transaction.
  Future<Result<MoneyContainer>> editWithOpening(
    String id,
    ContainerDetails details,
    Money opening,
  );
  Future<Result<MoneyContainer>> changeOpeningAmount(String id, Money opening);
  Future<Result<void>> reorder(List<String> activeIds);
  Future<Result<void>> archive(
    String id, {
    ArchiveDecision decision = ArchiveDecision.requireZero,
  });
  Future<Result<void>> restore(String id);
}
