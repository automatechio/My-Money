// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/container_repository_provider.dart';
import 'package:rasid/core/errors/app_failure.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/features/containers/presentation/container_form_screen.dart';

class RejectingRepository implements ContainerRepository {
  @override
  Future<Result<MoneyContainer>> create(
    ContainerDetails details,
    Money opening,
  ) async => const FailureResult(DuplicateContainerNameFailure());
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('form shows name, amount and duplicate-name errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          containerRepositoryProvider.overrideWithValue(RejectingRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const ContainerFormScreen(),
        ),
      ),
    );
    final save = find.byKey(const ValueKey('container-save'));
    final name = find.descendant(
      of: find.byKey(const ValueKey('container-name')),
      matching: find.byType(TextField),
    );
    final opening = find.byKey(const ValueKey('container-opening'));
    Future<void> saveForm() async {
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
    }

    await saveForm();
    expect(find.text(AppStrings.containerNameRequired), findsOneWidget);
    await tester.ensureVisible(name);
    await tester.enterText(name, 'Wallet');
    await tester.enterText(opening, '1.234');
    await saveForm();
    expect(find.text(AppStrings.containerOpeningInvalid), findsOneWidget);
    await tester.ensureVisible(opening);
    await tester.enterText(opening, '1.23');
    await saveForm();
    expect(find.text(AppStrings.containerNameDuplicate), findsOneWidget);
  });

  testWidgets('editing loads actual opening and warns on change', (
    tester,
  ) async {
    final now = DateTime.utc(2026);
    final container = MoneyContainer(
      id: 'id',
      details: const ContainerDetails(
        name: 'Wallet',
        icon: 'wallet',
        color: '#123456',
        type: ContainerType.cash,
      ),
      balance: const Money.piastres(9900),
      sortOrder: 0,
      archived: false,
      createdAt: now,
      updatedAt: now,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          containerRepositoryProvider.overrideWithValue(RejectingRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: ContainerFormScreen(
            initialContainer: container,
            initialOpening: const Money.piastres(1250),
          ),
        ),
      ),
    );
    final opening = find.byKey(const ValueKey('container-opening'));
    expect(tester.widget<TextField>(opening).controller!.text, '12.50');
    expect(find.text(AppStrings.openingBalanceWarning), findsNothing);
    await tester.enterText(opening, '13.00');
    await tester.pump();
    expect(find.text(AppStrings.openingBalanceWarning), findsOneWidget);
  });
}
