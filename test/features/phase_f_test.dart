// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_color_scheme.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/core/theme/appearance.dart';
import 'package:rasid/features/plans/plan_screens.dart';
import 'package:rasid/features/reminders/reminder_screen.dart';
import 'package:rasid/features/safety/backup_screen.dart';
import 'package:rasid/features/shell/presentation/app_shell.dart';
import 'package:rasid/main.dart';
import 'package:rasid/navigation/app_router.dart';

import '../fixtures/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('contrast preview keeps light and navy unchanged across locales', () {
    addTearDown(() => Language.arabic = false);
    double contrast(Color a, Color b) =>
        (a.computeLuminance() + 0.05) / (b.computeLuminance() + 0.05);
    for (final ar in [false, true]) {
      Language.arabic = ar;
      for (final brand in Brand.values) {
        for (final night in [true, false]) {
          final before = AppTheme.resolve(
            brand,
            night,
          ).extension<AppTokens>()!.color;
          final after = AppTheme.resolve(
            brand,
            night,
            contrast: true,
          ).extension<AppTokens>()!.color;
          if (!night || brand == Brand.navy) {
            expect(after.background, before.background);
            expect(after.surface, before.surface);
            expect(after.accent, before.accent);
          } else {
            expect(
              contrast(after.surface, after.background),
              greaterThan(contrast(before.surface, before.background)),
            );
            for (final surface in [
              after.surface,
              after.surfaceRaised,
              after.background,
            ]) {
              for (final color in [
                after.textPrimary,
                after.textSecondary,
                after.error,
                after.accent,
              ]) {
                expect(
                  contrast(color, surface),
                  greaterThanOrEqualTo(4.5),
                  reason: brand.name,
                );
              }
              expect(
                contrast(after.borderStrong, surface),
                greaterThanOrEqualTo(3),
              );
            }
          }
        }
      }
    }
  });
  testWidgets(
    'settings routes remain reachable with large type and both directions',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      final container = testContainer();
      addTearDown(container.dispose);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const RasidApp(),
        ),
      );
      final router = container.read(appRouterProvider);
      router.go('/settings');
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 8),
      );
      for (final ar in [false, true]) {
        await tester.runAsync(
          () => container.read(appearanceProvider.notifier).update(arabic: ar),
        );
        await tester.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 8),
        );
        for (final path in [
          'appearance',
          'privacy',
          'notifications',
          'plan',
          'backup',
          'updates',
        ]) {
          final tile = find.byKey(ValueKey('settings-$path'));
          await tester.ensureVisible(tile);
          await tester.pumpAndSettle(
            const Duration(milliseconds: 100),
            EnginePhase.sendSemanticsUpdate,
            const Duration(seconds: 8),
          );
          await tester.tap(tile);
          await tester.pumpAndSettle(
            const Duration(milliseconds: 100),
            EnginePhase.sendSemanticsUpdate,
            const Duration(seconds: 8),
          );
          expect(router.canPop(), isTrue);
          final screen = {
            'appearance': AppearanceScreen,
            'privacy': PrivacyScreen,
            'notifications': ReminderScreen,
            'plan': PlanSettingsScreen,
            'updates': UpdatesScreen,
            'backup': BackupScreen,
          }[path];
          expect(find.byType(screen!), findsOneWidget);
          expect(tester.takeException(), isNull);
          router.pop();
          await tester.pumpAndSettle(
            const Duration(milliseconds: 100),
            EnginePhase.sendSemanticsUpdate,
            const Duration(seconds: 8),
          );
        }
      }
      await tester.runAsync(
        () => container.read(appearanceProvider.notifier).update(arabic: false),
      );
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 8),
      );
    },
  );
}
