// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/transfer_repository.dart';
import 'package:rasid/features/home/presentation/home_controller.dart';
import 'package:rasid/features/transfers/transfer_controller.dart';
import 'package:rasid/features/transfers/transfer_screen.dart';

class RejectTransfer implements TransferRepository {
  @override
  Stream<Map<String, String>> savingsFor(String id) => Stream.value({});
  @override
  Future<Result<String>> create(
    TransferDraft draft, {
    bool archiveSource = false,
  }) async => FailureResult(
    draft.to == draft.from
        ? const InvalidTransferFailure.sameContainer()
        : const InvalidTransferFailure.nonPositiveAmount(),
  );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final date = DateTime.utc(2026);
  final rows = [
    for (final name in ['A', 'B'])
      MoneyContainer(
        id: name,
        details: ContainerDetails(
          name: name,
          icon: 'wallet',
          color: '#112233',
          type: ContainerType.cash,
        ),
        balance: Money.zero,
        sortOrder: 0,
        archived: false,
        createdAt: date,
        updatedAt: date,
      ),
  ];
  ProviderContainer makeScope() => ProviderContainer(
    overrides: [
      homeContainersProvider.overrideWith((ref) => Stream.value(rows)),
      transferRepositoryProvider.overrideWithValue(RejectTransfer()),
    ],
  );
  testWidgets('swap reverses direction and submits validation errors', (
    tester,
  ) async {
    final scope = makeScope();
    addTearDown(scope.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: scope,
        child: MaterialApp(theme: AppTheme.dark, home: const TransferScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey((true, rows.first.id))), findsOneWidget);
    await tester.tap(find.byIcon(Icons.swap_vert));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey((true, rows.last.id))), findsOneWidget);
    final save = find.text('Save');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Enter an amount above zero.'), findsOneWidget);
  });
  test('controller forwards invalid direction', () async {
    final scope = makeScope();
    addTearDown(scope.dispose);
    scope.listen(transferControllerProvider, (_, _) {});
    final result = await scope
        .read(transferControllerProvider.notifier)
        .submit(
          TransferDraft(
            from: 'a',
            to: 'a',
            amount: const Money.piastres(1),
            date: DateTime.utc(2026),
          ),
        );
    expect(result, isA<InvalidTransferFailure>());
  });
}
