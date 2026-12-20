import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';

bool rebalanceDue(DateTime? last, int days, AppClock clock) =>
    days > 0 &&
    (last == null ||
        clock.nowUtc().difference(last.toUtc()) >= Duration(days: days));

typedef BalanceCheck = ({
  Money expected,
  Money actual,
  Money difference,
  DateTime date,
  ReconciliationReason reason,
  String? note,
});

abstract interface class ReconciliationRepository {
  Stream<List<BalanceCheck>> history(String id);
  Future<Result<void>> reconcile(
    String id,
    Money actual,
    ReconciliationReason reason, {
    String? note,
    EntryDraft? purchase,
    String? incomePlan,
    Money? expectedBalance,
  });
}
