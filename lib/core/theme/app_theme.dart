// Flutter's Material API remains the UI framework for this application.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_color_scheme.dart';
import 'package:rasid/core/theme/app_tokens.dart';

abstract final class AppTheme {
  static ThemeData build(AppColorScheme colors, Brightness brightness) {
    final tokens = AppTokens(
      color: colors,
      elevation: AppElevation(brightness),
    );
    final text = tokens.text;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.accent,
      onPrimary: colors.textOnAccent,
      secondary: colors.accent,
      onSecondary: colors.textOnAccent,
      error: colors.error,
      onError: brightness == Brightness.dark
          ? colors.textInverse
          : colors.textOnAccent,
      surface: colors.surface,
      onSurface: colors.textPrimary,
    );
    final textTheme = TextTheme(
      displayLarge: text.displayXL,
      displayMedium: text.displayL,
      headlineLarge: text.headingL,
      headlineMedium: text.headingM,
      titleLarge: text.headingS,
      bodyLarge: text.bodyL,
      bodyMedium: text.bodyM,
      bodySmall: text.bodyS,
      labelLarge: text.label,
      labelSmall: text.caption,
    );
    return ThemeData(
      fontFamilyFallback: AppTextStyles.arabicFallback,
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      textTheme: textTheme,
      extensions: [tokens],
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: colors.textOnAccent,
          textStyle: text.label,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radius.sm),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceSunken,
        labelStyle: text.bodyM.copyWith(color: colors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radius.sm),
        ),
      ),
    );
  }

  static final navyDark = build(
    AppColorScheme.dark.branded(Brand.navy, true),
    Brightness.dark,
  );
  static final navyLight = build(
    AppColorScheme.light.branded(Brand.navy, false),
    Brightness.light,
  );
  static ThemeData resolve(Brand brand, bool night, {bool contrast = false}) {
    if (contrast && night && brand != Brand.navy) {
      return build(AppColorScheme.dark.enhanced(brand), Brightness.dark);
    }
    if (!Language.arabic && brand == Brand.navy) {
      return night ? navyDark : navyLight;
    }
    if (!Language.arabic && brand == Brand.gold && night) return midnightGold;
    return build(
      (night ? AppColorScheme.dark : AppColorScheme.light).branded(
        brand,
        night,
      ),
      night ? Brightness.dark : Brightness.light,
    );
  }

  static final dark = build(AppColorScheme.dark, Brightness.dark);
  static final light = build(AppColorScheme.light, Brightness.light);
  static final midnightGold = build(
    AppColorScheme.midnightGold,
    Brightness.dark,
  );
}
