// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_color_scheme.dart';
import 'package:rasid/core/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'actual Arabic and Latin glyphs use their own fonts at both scales',
    () async {
      for (final (family, file) in [
        ('Inter', 'Inter'),
        ('Space Grotesk', 'SpaceGrotesk'),
        ('Tajawal', 'Tajawal-Regular'),
      ]) {
        await (FontLoader(
          family,
        )..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
      }
      Language.arabic = true;
      addTearDown(() => Language.arabic = false);
      final theme = AppTheme.resolve(Brand.navy, false);
      for (final style in [
        theme.textTheme.bodyMedium!,
        theme.textTheme.displayLarge!,
      ]) {
        for (final scale in [1.0, 2.0]) {
          double measure(String sample, TextStyle face) {
            final painter = TextPainter(
              text: TextSpan(text: sample, style: face),
              textDirection: TextDirection.rtl,
              textScaler: TextScaler.linear(scale),
            )..layout();
            final width = painter.width;
            painter.dispose();
            return width;
          }

          for (final (sample, family) in [
            ('٢٬٣٢٣٫٢٣', 'Tajawal'),
            // Spaces are shared by both fonts and use the primary face.
            ('إجمالي', 'Tajawal'),
            ('المدخرات', 'Tajawal'),
            ('-12,345.67', style.fontFamily!),
            ('CIB', style.fontFamily!),
          ]) {
            final reference = style.copyWith(
              fontFamily: family,
              fontFamilyFallback: const [],
            );
            expect(
              measure(sample, style),
              closeTo(measure(sample, reference), 0.01),
              reason: sample,
            );
          }
        }
      }
    },
  );
}
