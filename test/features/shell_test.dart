// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/features/entries/entry_form.dart';
import 'package:rasid/features/home/presentation/home_tab.dart';
import 'package:rasid/features/shell/presentation/app_shell.dart';
import 'package:rasid/main.dart';
import 'package:rasid/navigation/app_router.dart';

import '../fixtures/test_container.dart';

void main() {
  testWidgets('first back warns at a tab root and nested routes pop normally', (
    tester,
  ) async {
    final scope = testContainer();
    addTearDown(scope.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: scope, child: const RasidApp()),
    );
    await tester.pumpAndSettle();
    final router = scope.read(appRouterProvider);
    router.go('/settings/plan');
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/settings');
    expect(find.text('Press back again to exit'), findsNothing);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Press back again to exit'), findsOneWidget);
    var exits = 0;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemNavigator.pop') exits++;
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exits, 1);
  });
  testWidgets('reselecting the active tab scrolls its content to the top', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 350);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = testContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const RasidApp()),
    );
    await tester.pumpAndSettle();
    final controller = tester.widget<HomeTab>(find.byType(HomeTab)).controller;
    expect(controller.position.maxScrollExtent, greaterThan(0));
    controller.jumpTo(controller.position.maxScrollExtent / 2);
    await tester.pump();
    final savedOffset = controller.offset;
    await tester.tap(
      find.descendant(
        of: find.byType(AppTabBar),
        matching: find.text(AppStrings.plan),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AppTabBar),
        matching: find.text(AppStrings.home),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.offset, savedOffset);
    await tester.tap(
      find.descendant(
        of: find.byType(AppTabBar),
        matching: find.text(AppStrings.home),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.offset, 0);
  });
  testWidgets(
    'tabs preserve their navigation stacks and hide the add button in settings',
    (tester) async {
      final container = testContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const RasidApp(),
        ),
      );
      await tester.pumpAndSettle();
      final router = container.read(appRouterProvider);
      expect(router.routerDelegate.currentConfiguration.uri.path, '/home');
      expect(find.byType(FloatingActionButton), findsOneWidget);
      router.go('/home/container/example');
      await tester.pumpAndSettle();
      Future<void> tab(String label) async {
        await tester.tap(
          find.descendant(
            of: find.byType(AppTabBar),
            matching: find.text(label),
          ),
        );
        await tester.pumpAndSettle();
      }

      await tab(AppStrings.plan);
      expect(router.routerDelegate.currentConfiguration.uri.path, '/plan');
      await tab(AppStrings.home);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/home/container/example',
      );
      await tab(AppStrings.home);
      expect(router.routerDelegate.currentConfiguration.uri.path, '/home');
      await tab(AppStrings.activity);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      await tab(AppStrings.settings);
      expect(find.byType(FloatingActionButton), findsNothing);
      await tester.tap(find.text(AppStrings.light));
      await tester.pumpAndSettle();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).theme,
        AppTheme.navyLight,
      );
    },
  );
  for (final (label, path) in [
    (AppStrings.purchase, '/entry/purchase'),
    (AppStrings.income, '/entry/income'),
    (AppStrings.transfer, '/transfer'),
  ]) {
    testWidgets(
      'quick action $label navigates and returns to the current tab',
      (tester) async {
        final container = testContainer();
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const RasidApp(),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        final router = container.read(appRouterProvider);
        if (label != AppStrings.transfer) {
          expect(
            tester.widget<EntryForm>(find.byType(EntryForm)).income,
            label == AppStrings.income,
          );
        }
        expect(
          router
              .routerDelegate
              .currentConfiguration
              .matches
              .last
              .matchedLocation,
          path,
        );
        router.pop();
        await tester.pumpAndSettle();
        expect(router.routerDelegate.currentConfiguration.uri.path, '/home');
      },
    );
  }
}
