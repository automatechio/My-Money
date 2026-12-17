// Flutter's Material API remains the UI framework for this application.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/theme/app_color_scheme.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/core/theme/theme_controller.dart';
import 'package:rasid/main.dart';

import '../fixtures/test_container.dart';

void main() {
  double contrast(Color a, Color b) {
    final l1 = a.computeLuminance();
    final l2 = b.computeLuminance();
    return (l1 > l2 ? l1 + .05 : l2 + .05) / (l1 > l2 ? l2 + .05 : l1 + .05);
  }

  for (final (name, scheme) in [
    ('dark', AppColorScheme.dark),
    ('light', AppColorScheme.light),
    ('gold', AppColorScheme.midnightGold),
  ]) {
    test('$name text meets AA on surfaces', () {
      for (final surface in [
        scheme.background,
        scheme.surface,
        scheme.surfaceRaised,
        scheme.surfaceSunken,
      ]) {
        for (final text in [
          scheme.textPrimary,
          scheme.textSecondary,
          scheme.textTertiary,
        ]) {
          expect(
            contrast(text, surface),
            greaterThanOrEqualTo(4.5),
            reason: '$text on $surface',
          );
        }
      }
      expect(
        contrast(scheme.textOnAccent, scheme.accent),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(
          scheme.accentOnSubtle,
          Color.alphaBlend(scheme.accentSubtle, scheme.surface),
        ),
        greaterThanOrEqualTo(4.5),
      );
    });
  }
  test('theme extension interpolates colors and preserves endpoints', () {
    final a = AppTheme.dark.extension<AppTokens>()!;
    final b = AppTheme.light.extension<AppTokens>()!;
    expect(a.lerp(b, 0).color.surface, a.color.surface);
    expect(a.lerp(b, 1).color.surface, b.color.surface);
    expect(
      a.lerp(b, .5).color.surface,
      Color.lerp(a.color.surface, b.color.surface, .5),
    );
    expect(a.copyWith().color, a.color);
  });
  testWidgets('theme selection and reduced motion propagate', (tester) async {
    final container = testContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const RasidApp()),
    );
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).theme,
      AppTheme.navyDark,
    );
    final write = container
        .read(themeControllerProvider.notifier)
        .select(AppThemeMode.midnightGold);
    await tester.runAsync(() async {
      await write;
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final intermediate = Theme.of(tester.element(find.byType(SizedBox).last))
        .extension<AppTokens>()!
        .color
        .background;
    expect(intermediate, isNot(AppTheme.navyDark.scaffoldBackgroundColor));
    expect(intermediate, isNot(AppColorScheme.midnightGold.background));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).theme,
      AppTheme.midnightGold,
    );
    const motion = MotionConfig(reducedMotion: true);
    expect(motion.duration(const AppMotion().slow), const AppMotion().fast);
    expect(motion.enableLooping, isFalse);
  });
}
