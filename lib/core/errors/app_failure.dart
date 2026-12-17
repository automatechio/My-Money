import 'package:rasid/core/money/money.dart';

sealed class AppFailure {
  const AppFailure();
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure();
}

final class StorageFailure extends AppFailure {
  const StorageFailure();
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure();
}

final class ConflictFailure extends AppFailure {
  const ConflictFailure();
}

final class SecurityFailure extends AppFailure {
  const SecurityFailure();
}

final class BackupFailure extends AppFailure {
  const BackupFailure();
}

sealed class FinancialFailure extends AppFailure {
  const FinancialFailure();
}

final class InsufficientFundsFailure extends FinancialFailure {
  const InsufficientFundsFailure({
    required this.containerName,
    required this.available,
    required this.requiredAmount,
  });

  final String containerName;
  final Money available;
  final Money requiredAmount;
}

final class EarlyFundingFailure extends FinancialFailure {
  const EarlyFundingFailure(this.shortfall);
  final Money shortfall;
}

final class PlanOverAllocatedFailure extends FinancialFailure {
  const PlanOverAllocatedFailure(this.overage);
  final Money overage;
}

enum InvalidTransferReason { sameContainer, nonPositiveAmount, negativeFee }

final class InvalidTransferFailure extends FinancialFailure {
  const InvalidTransferFailure.sameContainer()
    : reason = InvalidTransferReason.sameContainer;
  const InvalidTransferFailure.nonPositiveAmount()
    : reason = InvalidTransferReason.nonPositiveAmount;
  const InvalidTransferFailure.negativeFee()
    : reason = InvalidTransferReason.negativeFee;
  final InvalidTransferReason reason;
}

final class DuplicateContainerNameFailure extends FinancialFailure {
  const DuplicateContainerNameFailure();
}

final class ArchivedContainerFailure extends FinancialFailure {
  const ArchivedContainerFailure();
}

final class TransferIntegrityFailure extends FinancialFailure {
  const TransferIntegrityFailure();
}

final class MultipleRemainderBranchesFailure extends FinancialFailure {
  const MultipleRemainderBranchesFailure();
}

final class MissingOpeningEntryFailure extends FinancialFailure {
  const MissingOpeningEntryFailure();
}

final class LedgerIntegrityFailure extends FinancialFailure {
  const LedgerIntegrityFailure();
}
