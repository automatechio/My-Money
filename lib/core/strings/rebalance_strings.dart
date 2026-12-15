import 'package:rasid/domain/enums/database_enums.dart';

abstract final class RebalanceStrings {
  static const title = 'Rebalance',
      history = 'Rebalance history',
      due = 'Rebalance due',
      expected = 'App balance',
      actual = 'Real balance',
      negative = 'Negative balance',
      difference = 'Difference',
      reason = 'Reason',
      failed = 'Check the amount and try again.',
      empty = 'No balance checks yet.',
      confirm = 'Record balance check',
      missing = 'Select a reason.',
      note = 'Note';
  static const reasons = <ReconciliationReason, String>{
    ReconciliationReason.forgottenExpense: 'Forgotten purchase',
    ReconciliationReason.fee: 'Bank or wallet fee',
    ReconciliationReason.interest: 'Interest or cashback',
    ReconciliationReason.lostFound: 'Lost or found money',
    ReconciliationReason.unknown: 'Unknown adjustment',
    ReconciliationReason.checkedOk: 'Balance confirmed',
  };
}
