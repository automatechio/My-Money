import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/database/daos/containers_dao.dart';
import 'package:rasid/domain/engine/installment.dart';

Never reject(AppFailure failure) => throw _Rejected(failure);

final class _Rejected implements Exception {
  const _Rejected(this.failure);
  final AppFailure failure;
}

Future<Result<T>> ledgerTransaction<T>(
  AppDatabase db,
  Future<T> Function() write,
) async {
  try {
    return Success(await db.transaction(write));
  } on _Rejected catch (error) {
    return FailureResult(error.failure);
  } on BudgetViolation {
    return const FailureResult(ConflictFailure());
  } on RangeError {
    return const FailureResult(ValidationFailure());
  } on Exception {
    return const FailureResult(StorageFailure());
  }
}

Future<ContainerRecord> activeContainer(ContainersDao dao, String id) async {
  final row = await dao.find(id);
  if (row == null) reject(const NotFoundFailure());
  if (row.isArchived != 0) reject(const ArchivedContainerFailure());
  return row;
}
