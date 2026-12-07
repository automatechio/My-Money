import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/container_repository_provider.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/containers/presentation/container_form_controller.dart';

const details = ContainerDetails(
  name: 'Wallet',
  icon: 'wallet',
  color: '#123456',
  type: ContainerType.cash,
);

class FakeContainerRepository implements ContainerRepository {
  int createCalls = 0;
  int editCalls = 0;
  Money? opening;
  String? editedId;
  Completer<Result<MoneyContainer>>? pending;
  AppFailure? failure;
  bool throws = false;

  Future<Result<MoneyContainer>> answer(ContainerDetails details) async {
    if (throws) throw Exception('storage unavailable');
    if (pending != null) return pending!.future;
    if (failure != null) return FailureResult(failure!);
    final now = DateTime.utc(2026);
    return Success(
      MoneyContainer(
        id: 'id',
        details: details,
        balance: opening!,
        sortOrder: 0,
        archived: false,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  @override
  Future<Result<MoneyContainer>> create(
    ContainerDetails details,
    Money opening,
  ) {
    createCalls++;
    this.opening = opening;
    return answer(details);
  }

  @override
  Future<Result<MoneyContainer>> editWithOpening(
    String id,
    ContainerDetails details,
    Money opening,
  ) {
    editCalls++;
    editedId = id;
    this.opening = opening;
    return answer(details);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeContainerRepository repository;
  late ContainerFormController controller;
  late ProviderContainer scope;
  setUp(() {
    repository = FakeContainerRepository();
    scope = ProviderContainer(
      overrides: [containerRepositoryProvider.overrideWithValue(repository)],
    );
    scope.listen(containerFormControllerProvider, (_, _) {});
    controller = scope.read(containerFormControllerProvider.notifier);
  });
  tearDown(() => scope.dispose());

  test('creates with exact piastres', () async {
    final result = await controller.submit(
      details: details,
      openingText: '123.45',
    );
    expect(result.succeeded, isTrue);
    expect(repository.createCalls, 1);
    expect(repository.opening, const Money.piastres(12345));
  });

  test('edits details and opening together', () async {
    final result = await controller.submit(
      id: 'existing',
      details: details,
      openingText: '50.01',
    );
    expect(result.succeeded, isTrue);
    expect(repository.editedId, 'existing');
    expect(repository.editCalls, 1);
    expect(repository.createCalls, 0);
    expect(repository.opening, const Money.piastres(5001));
  });

  test(
    'rejects blank name and invalid or overflowing amounts before writing',
    () async {
      const emptyName = ContainerDetails(
        name: '  ',
        icon: 'wallet',
        color: '#123456',
        type: ContainerType.cash,
      );
      expect(
        (await controller.submit(details: emptyName, openingText: '1')).error,
        ContainerFormError.nameRequired,
      );
      for (final invalid in [
        '1.234',
        'abc',
        '-1',
        '999999999999999999999999999',
      ]) {
        expect(
          (await controller.submit(
            details: details,
            openingText: invalid,
          )).error,
          ContainerFormError.invalidOpening,
          reason: invalid,
        );
      }
      expect(repository.createCalls, 0);
    },
  );

  test(
    'allows signed opening only when negative balances are enabled',
    () async {
      const negative = ContainerDetails(
        name: 'Credit',
        icon: 'card',
        color: '#123456',
        type: ContainerType.card,
        allowNegative: true,
      );
      final result = await controller.submit(
        details: negative,
        openingText: '-2.50',
      );
      expect(result.succeeded, isTrue);
      expect(repository.opening, const Money.piastres(-250));
    },
  );

  test('unexpected repository exception becomes storage failure and unlocks submit', () async {
    repository.throws = true;
    final result = await controller.submit(details: details, openingText: '1');
    expect(result.failure, isA<StorageFailure>());
    expect(controller.submitting, isFalse);
  });

  test('preserves typed repository failure', () async {
    repository.failure = const DuplicateContainerNameFailure();
    final result = await controller.submit(details: details, openingText: '1');
    expect(result.failure, isA<DuplicateContainerNameFailure>());
    expect(result.succeeded, isFalse);
  });

  test('prevents duplicate submit while repository is pending', () async {
    repository.pending = Completer<Result<MoneyContainer>>();
    final first = controller.submit(details: details, openingText: '1');
    expect(controller.submitting, isTrue);
    final second = await controller.submit(details: details, openingText: '1');
    expect(second.error, ContainerFormError.alreadySubmitting);
    expect(repository.createCalls, 1);
    repository.pending!.complete(const FailureResult(StorageFailure()));
    await first;
    expect(controller.submitting, isFalse);
  });
}
