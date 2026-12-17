import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/container_repository_provider.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/domain/repositories/container_repository.dart';

/// Formats exact piastres for editing without floating-point conversions.
String formatContainerOpening(Money amount) {
  final value = BigInt.from(amount.value);
  final digits = value.abs();
  final fraction = (digits % BigInt.from(100)).toString().padLeft(2, '0');
  return '${value.isNegative ? '-' : ''}${digits ~/ BigInt.from(100)}.$fraction';
}

enum ContainerFormError {
  nameRequired,
  nameTooLong,
  descriptionTooLong,
  invalidOpening,
  alreadySubmitting,
}

/// A submission either returns a saved container, a field error, or a typed
/// repository failure. The form owns the presentation of each error.
final class ContainerFormOutcome {
  const ContainerFormOutcome._({this.container, this.error, this.failure});
  const ContainerFormOutcome.saved(MoneyContainer value)
    : this._(container: value);
  const ContainerFormOutcome.invalid(ContainerFormError value)
    : this._(error: value);
  const ContainerFormOutcome.failed(AppFailure value) : this._(failure: value);

  final MoneyContainer? container;
  final ContainerFormError? error;
  final AppFailure? failure;
  bool get succeeded => container != null;
}

final containerFormControllerProvider =
    AsyncNotifierProvider.autoDispose<ContainerFormController, bool>(
      ContainerFormController.new,
    );

/// Validates form input and prevents concurrent duplicate writes.
final class ContainerFormController extends AsyncNotifier<bool> {
  @override
  bool build() => false;

  bool get submitting => state.value ?? false;

  Future<ContainerFormOutcome> submit({
    String? id,
    required ContainerDetails details,
    required String openingText,
  }) async {
    if (submitting) {
      return const ContainerFormOutcome.invalid(
        ContainerFormError.alreadySubmitting,
      );
    }
    final name = details.name.trim();
    if (name.isEmpty) {
      return const ContainerFormOutcome.invalid(
        ContainerFormError.nameRequired,
      );
    }
    if (name.length > 30) {
      return const ContainerFormOutcome.invalid(ContainerFormError.nameTooLong);
    }
    if ((details.description?.length ?? 0) > 200) {
      return const ContainerFormOutcome.invalid(
        ContainerFormError.descriptionTooLong,
      );
    }
    final parsed = Money.parse(
      Language.input(openingText),
      allowNegative: details.allowNegative,
    );
    if (parsed is! Success<Money>) {
      return const ContainerFormOutcome.invalid(
        ContainerFormError.invalidOpening,
      );
    }

    state = const AsyncData(true);
    try {
      final repository = ref.read(containerRepositoryProvider);
      final result = id == null
          ? await repository.create(details, parsed.value)
          : await repository.editWithOpening(id, details, parsed.value);
      return switch (result) {
        Success<MoneyContainer>(:final value) => ContainerFormOutcome.saved(
          value,
        ),
        FailureResult<MoneyContainer>(:final failure) =>
          ContainerFormOutcome.failed(failure),
      };
    } on Exception {
      return const ContainerFormOutcome.failed(StorageFailure());
    } finally {
      if (ref.mounted) state = const AsyncData(false);
    }
  }
}
