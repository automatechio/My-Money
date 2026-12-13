// ignore_for_file: deprecated_member_use
import 'dart:async';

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
import 'package:rasid/features/home/presentation/home_controller.dart';
import 'package:rasid/features/home/presentation/home_tab.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

import '../../fixtures/test_container.dart';

class RejectReorderRepository implements ContainerRepository {
  RejectReorderRepository(this.delegate);
  final ContainerRepository delegate;
  @override
  Stream<List<MoneyContainer>> watchActive() => delegate.watchActive();
  @override
  Stream<Map<String, Money>> watchNetWorth() => delegate.watchNetWorth();
  @override
  Future<Result<void>> reorder(List<String> ids) async =>
      const FailureResult(StorageFailure());
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> flushStreams(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pumpAndSettle();
}

Future<MoneyContainer> create(
  ContainerRepository repository,
  String name,
  int amount, {
  String currency = 'EGP',
  bool includeInTotal = true,
}) async {
  final result = await repository.create(
    ContainerDetails(
      name: name,
      icon: 'wallet',
      color: '#123456',
      type: ContainerType.cash,
      currency: currency,
      includeInTotal: includeInTotal,
    ),
    Money.piastres(amount),
  );
  return (result as Success<MoneyContainer>).value;
}

Future<void> mountHome(WidgetTester tester, ProviderContainer container) async {
  tester.view.physicalSize = const Size(600, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final scroll = ScrollController();
  addTearDown(scroll.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.dark,
        home: HomeTab(controller: scroll),
      ),
    ),
  );
  await flushStreams(tester);
}

void main() {
  testWidgets('shows loading while repository streams have not emitted', (
    tester,
  ) async {
    final containers = StreamController<List<MoneyContainer>>();
    final totals = StreamController<Map<String, Money>>();
    addTearDown(containers.close);
    addTearDown(totals.close);
    final container = ProviderContainer(
      overrides: [
        homeContainersProvider.overrideWith((ref) => containers.stream),
        homeTotalsProvider.overrideWith((ref) => totals.stream),
      ],
    );
    addTearDown(container.dispose);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: HomeTab(controller: scroll),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(LoadingSkeleton), findsOneWidget);
    expect(find.byKey(const ValueKey('home-empty')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('shows stream error even when other stream is pending', (
    tester,
  ) async {
    final pending = StreamController<Map<String, Money>>();
    addTearDown(pending.close);
    final container = ProviderContainer(
      overrides: [
        homeContainersProvider.overrideWith(
          (ref) => Stream<List<MoneyContainer>>.error(StateError('test error')),
        ),
        homeTotalsProvider.overrideWith((ref) => pending.stream),
      ],
    );
    addTearDown(container.dispose);
    await mountHome(tester, container);
    expect(find.text(AppStrings.homeLoadError), findsOneWidget);
    expect(find.text(AppStrings.retry), findsOneWidget);
    expect(find.byType(LoadingSkeleton), findsNothing);
  });

  testWidgets('shows a recoverable error when a stream fails', (tester) async {
    final container = ProviderContainer(
      overrides: [
        homeContainersProvider.overrideWith(
          (ref) => Stream<List<MoneyContainer>>.error(StateError('test error')),
        ),
        homeTotalsProvider.overrideWith(
          (ref) => Stream.value(<String, Money>{}),
        ),
      ],
    );
    addTearDown(container.dispose);
    await mountHome(tester, container);
    expect(find.text(AppStrings.homeLoadError), findsOneWidget);
    expect(find.text(AppStrings.retry), findsOneWidget);
    expect(find.byKey(const ValueKey('home-empty')), findsNothing);
  });

  testWidgets('empty home invites creation and shows no container cards', (
    tester,
  ) async {
    final container = testContainer();
    addTearDown(container.dispose);
    await mountHome(tester, container);
    expect(find.byKey(const ValueKey('home-empty')), findsOneWidget);
    expect(find.text(AppStrings.createFirstContainer), findsOneWidget);
    expect(find.byKey(const ValueKey('home-reorderable')), findsNothing);
  });

  testWidgets('separate totals update live and omit excluded containers', (
    tester,
  ) async {
    final container = testContainer();
    addTearDown(container.dispose);
    final repository = container.read(containerRepositoryProvider);
    final wallet = (await tester.runAsync(
      () => create(repository, 'Wallet', 1000),
    ))!;
    final dollars = (await tester.runAsync(
      () => create(repository, 'Dollars', 2000, currency: 'USD'),
    ))!;
    final excluded = (await tester.runAsync(
      () => create(repository, 'Excluded', 9900, includeInTotal: false),
    ))!;
    await mountHome(tester, container);
    for (final record in [wallet, dollars, excluded]) {
      expect(find.byKey(ValueKey('home-card-${record.id}')), findsOneWidget);
    }
    AnimatedMoneyText total(String currency) =>
        tester.widget<AnimatedMoneyText>(
          find.byKey(ValueKey('home-total-$currency')),
        );
    expect(total('EGP').money, const Money.piastres(1000));
    expect(total('USD').money, const Money.piastres(2000));
    expect(total('USD').currencyCode, 'USD');
    final dollarCard = tester.widget<MoneyText>(
      find.descendant(
        of: find.byKey(ValueKey('home-card-${dollars.id}')),
        matching: find.byType(MoneyText),
      ),
    );
    expect(dollarCard.currencyCode, 'USD');
    final added = (await tester.runAsync(
      () => create(repository, 'Savings', 2500),
    ))!;
    await flushStreams(tester);
    expect(find.byKey(ValueKey('home-card-${added.id}')), findsOneWidget);
    expect(total('EGP').money, const Money.piastres(3500));
    expect(total('USD').money, const Money.piastres(2000));
  });

  testWidgets('failed reorder shows an error and retains original order', (
    tester,
  ) async {
    final backing = testContainer();
    addTearDown(backing.dispose);
    final repository = backing.read(containerRepositoryProvider);
    final first = (await tester.runAsync(
      () => create(repository, 'First', 100),
    ))!;
    final second = (await tester.runAsync(
      () => create(repository, 'Second', 200),
    ))!;
    final container = ProviderContainer(
      overrides: [
        containerRepositoryProvider.overrideWithValue(
          RejectReorderRepository(repository),
        ),
      ],
    );
    addTearDown(container.dispose);
    await mountHome(tester, container);
    final start = tester.getCenter(
      find.byKey(ValueKey('home-drag-${first.id}')),
    );
    final target =
        tester.getBottomRight(find.byKey(ValueKey('home-card-${second.id}'))) +
        const Offset(-60, 50);
    final gesture = await tester.startGesture(start);
    await tester.pump(const Duration(milliseconds: 600));
    for (var step = 1; step <= 10; step++) {
      await gesture.moveTo(Offset.lerp(start, target, step / 10)!);
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(AppStrings.reorderError), findsOneWidget);
    final rows = await tester.runAsync(() => repository.watchActive().first);
    expect(rows!.map((item) => item.id), [first.id, second.id]);
    expect(
      tester.getTopLeft(find.byKey(ValueKey('home-card-${first.id}'))).dy,
      lessThan(
        tester.getTopLeft(find.byKey(ValueKey('home-card-${second.id}'))).dy,
      ),
    );
  });

  testWidgets('dragging a container persists the new ordering', (tester) async {
    final container = testContainer();
    addTearDown(container.dispose);
    final repository = container.read(containerRepositoryProvider);
    final first = (await tester.runAsync(
      () => create(repository, 'First', 100),
    ))!;
    final second = (await tester.runAsync(
      () => create(repository, 'Second', 200),
    ))!;
    await mountHome(tester, container);
    final firstHandle = find.byKey(ValueKey('home-drag-${first.id}'));
    await tester.ensureVisible(firstHandle);
    final start = tester.getCenter(firstHandle);
    final target =
        tester.getBottomRight(find.byKey(ValueKey('home-card-${second.id}'))) +
        const Offset(-60, 50);
    final gesture = await tester.startGesture(start);
    await tester.pump(const Duration(milliseconds: 600));
    for (var step = 1; step <= 10; step++) {
      await gesture.moveTo(Offset.lerp(start, target, step / 10)!);
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await flushStreams(tester);
    final actual = await tester.runAsync(() => repository.watchActive().first);
    expect(actual!.map((record) => record.id).toList(), [second.id, first.id]);
  });
}
