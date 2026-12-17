// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/formatting/money_formatter.dart';
import 'package:rasid/core/icons/icon_registry.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_color_scheme.dart';
import 'package:rasid/core/theme/appearance.dart';
import 'package:rasid/core/theme/theme_controller.dart';
import 'package:rasid/features/shell/presentation/app_shell.dart';
import 'package:rasid/main.dart';
import 'package:rasid/navigation/app_router.dart';

import '../fixtures/test_container.dart';

void main() {
  test(
    'all icon keys have accessible Arabic labels and two independent layers',
    () {
      Language.arabic = true;
      addTearDown(() => Language.arabic = false);
      final keys = IconRegistry.groups.values.expand((items) => items).toSet();
      expect(keys.length, greaterThan(150));
      expect(Language.input('١٢٣٫٤٥'), '123.45');
      expect(keys, IconRegistry.icons.keys.toSet());
      for (final id in keys) {
        expect(IconRegistry.label(id).tr, matches(RegExp('[ء-ي]')), reason: id);
        expect(
          IconRegistry.shadows[id]!.codePoint + 1,
          IconRegistry.icons[id]!.codePoint,
        );
      }
    },
  );
  testWidgets(
    'switch language in settings, preserve tabs, all palette modes and digit choices',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      const updates = MethodChannel('rasid/updates');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(updates, (call) async => null);
      addTearDown(() => messenger.setMockMethodCallHandler(updates, null));
      final c = testContainer();
      addTearDown(c.dispose);
      tester.view.physicalSize = const Size(370, 860);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: c, child: const RasidApp()),
      );
      await tester.pumpAndSettle();
      c.read(appRouterProvider).go('/settings');
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('العربية').last);
      await tester.pumpAndSettle();
      expect(Language.arabic, isTrue);
      expect(
        Directionality.of(tester.element(find.byType(AppTabBar))),
        TextDirection.rtl,
      );
      expect(find.text('الرئيسية'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppTabBar),
          matching: find.byType(DuoIcon),
        ),
        findsNWidgets(4),
      );
      expect(
        MoneyFormatter().format(const Money.piastres(12345)),
        contains('١٢٣'),
      );
      final controller = c.read(appearanceProvider.notifier);
      await controller.update(eastern: false);
      await tester.pumpAndSettle();
      expect(
        MoneyFormatter().format(const Money.piastres(12345)),
        contains('123.45'),
      );
      for (final brand in Brand.values) {
        await controller.update(brand: brand);
        for (final mode in [AppThemeMode.dark, AppThemeMode.light]) {
          await c.read(themeControllerProvider.notifier).select(mode);
          await tester.pumpAndSettle();
          final theme = tester
              .widget<MaterialApp>(find.byType(MaterialApp))
              .theme!;
          expect(
            theme.brightness,
            mode == AppThemeMode.dark ? Brightness.dark : Brightness.light,
          );
          expect(theme.textTheme.bodyMedium!.fontFamily, 'Inter');
          expect(theme.textTheme.displayLarge!.fontFamily, 'Space Grotesk');
          expect(theme.textTheme.bodyMedium!.fontFamilyFallback, ['Tajawal']);
          expect(theme.textTheme.titleMedium!.fontFamilyFallback, ['Tajawal']);
        }
      }
      await loadAppearance();
      expect(Language.arabic, isTrue);
      await controller.update(arabic: false);
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget);
    },
  );
}
