// Flutter's Material API remains the UI framework for this application.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:rasid/core/theme/primitive_colors.dart';

enum Brand {
  navy('Navy & emerald', 0xff076B58, 0xff5FE0B0),
  emerald('Emerald', 0xff086253, 0xff70E1B7),
  violet('Violet', 0xff5736AE, 0xffC1A7FF),
  gold('Midnight Gold', 0xff885800, 0xffF5C869);

  const Brand(this.label, this.day, this.night);
  final String label;
  final int day, night;
}

@immutable
class AppColorScheme {
  const AppColorScheme({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSunken,
    required this.surfaceOverlay,
    required this.border,
    required this.borderStrong,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textOnAccent,
    required this.textInverse,
    required this.accent,
    required this.accentHover,
    required this.accentPressed,
    required this.accentSubtle,
    required this.accentOnSubtle,
    required this.income,
    required this.expense,
    required this.transfer,
    required this.savings,
    required this.stateNormal,
    required this.stateAttention,
    required this.stateWarning,
    required this.stateOver,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.focusRing,
    required this.selectionTint,
    required this.skeletonBase,
    required this.skeletonHighlight,
  });
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceSunken;
  final Color surfaceOverlay;
  final Color border;
  final Color borderStrong;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textOnAccent;
  final Color textInverse;
  final Color accent;
  final Color accentHover;
  final Color accentPressed;
  final Color accentSubtle;
  final Color accentOnSubtle;
  final Color income;
  final Color expense;
  final Color transfer;
  final Color savings;
  final Color stateNormal;
  final Color stateAttention;
  final Color stateWarning;
  final Color stateOver;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color focusRing;
  final Color selectionTint;
  final Color skeletonBase;
  final Color skeletonHighlight;
  AppColorScheme branded(Brand brand, bool night) {
    if (brand == Brand.violet) return this;
    if (brand == Brand.gold && night) return midnightGold;
    final panel = brand == Brand.emerald
        ? const Color(0xff10332D)
        : const Color(0xff172941);
    final accent = Color(night ? brand.night : brand.day);
    return AppColorScheme(
      background: night
          ? (brand == Brand.emerald
                ? const Color(0xff081F1C)
                : const Color(0xff0D1A2E))
          : const Color(0xffF5F8FC),
      surface: night ? panel : const Color(0xffffffff),
      surfaceRaised: night
          ? Color.lerp(panel, const Color(0xffffffff), 0.06)!
          : const Color(0xffEDF2F7),
      surfaceSunken: night
          ? Color.lerp(panel, const Color(0xff000000), 0.2)!
          : const Color(0xffEFF4F8),
      surfaceOverlay: surfaceOverlay,
      border: border,
      borderStrong: borderStrong,
      divider: divider,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      textTertiary: textTertiary,
      textOnAccent: night ? const Color(0xff091929) : const Color(0xffffffff),
      textInverse: textInverse,
      accent: accent,
      accentHover: accent,
      accentPressed: Color.lerp(accent, textInverse, 0.12)!,
      accentSubtle: accent.withValues(alpha: 0.14),
      accentOnSubtle: accent,
      income: income,
      expense: expense,
      transfer: transfer,
      savings: savings,
      stateNormal: stateNormal,
      stateAttention: stateAttention,
      stateWarning: stateWarning,
      stateOver: stateOver,
      success: success,
      warning: warning,
      error: error,
      info: info,
      focusRing: accent,
      selectionTint: accent.withValues(alpha: 0.16),
      skeletonBase: skeletonBase,
      skeletonHighlight: skeletonHighlight,
    );
  }

  /// Optional deeper backgrounds with brighter cards. Navy stays unchanged.
  AppColorScheme enhanced(Brand brand) {
    if (brand == Brand.navy) return branded(brand, true);
    final (base, panel, raised, action, secondary) = switch (brand) {
      Brand.violet => (
        0xff10101c,
        0xff29283f,
        0xff393853,
        0xffc6b4ff,
        0xffd1cee4,
      ),
      Brand.emerald => (
        0xff0b1419,
        0xff20333a,
        0xff30474f,
        0xff70e1b7,
        0xffc4d6dc,
      ),
      _ => (0xff0b1422, 0xff223044, 0xff32435a, 0xffe4c381, 0xffd2d7e1),
    };
    final accent = Color(action);
    return AppColorScheme(
      background: Color(base),
      surface: Color(panel),
      surfaceRaised: Color(raised),
      surfaceSunken: Color(base),
      surfaceOverlay: surfaceOverlay,
      border: const Color(0x44ffffff),
      borderStrong: const Color(0xffa1a6bb),
      divider: const Color(0x26ffffff),
      textPrimary: textPrimary,
      textSecondary: Color(secondary),
      textTertiary: Color(secondary),
      textOnAccent: Color(base),
      textInverse: textInverse,
      accent: accent,
      accentHover: accent,
      accentPressed: accent,
      accentSubtle: accent.withValues(alpha: 0.12),
      accentOnSubtle: accent,
      income: income,
      expense: expense,
      transfer: transfer,
      savings: savings,
      stateNormal: stateNormal,
      stateAttention: stateAttention,
      stateWarning: stateWarning,
      stateOver: const Color(0xffffa8ab),
      success: success,
      warning: warning,
      error: const Color(0xffffa8ab),
      info: info,
      focusRing: accent,
      selectionTint: accent.withValues(alpha: 0.16),
      skeletonBase: Color(panel),
      skeletonHighlight: Color(raised),
    );
  }

  static const dark = AppColorScheme(
    background: PrimitiveColors.neutral950,
    surface: PrimitiveColors.neutral850,
    surfaceRaised: PrimitiveColors.neutral800,
    surfaceSunken: PrimitiveColors.neutral900,
    surfaceOverlay: PrimitiveColors.color99000000,
    border: PrimitiveColors.color14FFFFFF,
    borderStrong: PrimitiveColors.color29FFFFFF,
    divider: PrimitiveColors.color0FFFFFFF,
    textPrimary: PrimitiveColors.colorFFF4F4F8,
    textSecondary: PrimitiveColors.colorFFA9A9B8,
    textTertiary: PrimitiveColors.colorFF9999A9,
    textOnAccent: PrimitiveColors.neutral0,
    textInverse: PrimitiveColors.colorFF16161E,
    accent: PrimitiveColors.violet500,
    accentHover: PrimitiveColors.violet400,
    accentPressed: PrimitiveColors.violet600,
    accentSubtle: PrimitiveColors.color296B3FE7,
    accentOnSubtle: PrimitiveColors.violet300,
    income: PrimitiveColors.green400,
    expense: PrimitiveColors.colorFFF4F4F8,
    transfer: PrimitiveColors.blue400,
    savings: PrimitiveColors.teal400,
    stateNormal: PrimitiveColors.green400,
    stateAttention: PrimitiveColors.amber400,
    stateWarning: PrimitiveColors.amber500,
    stateOver: PrimitiveColors.red500,
    success: PrimitiveColors.green400,
    warning: PrimitiveColors.amber500,
    error: PrimitiveColors.red500,
    info: PrimitiveColors.blue400,
    focusRing: PrimitiveColors.violet400,
    selectionTint: PrimitiveColors.color336B3FE7,
    skeletonBase: PrimitiveColors.neutral800,
    skeletonHighlight: PrimitiveColors.neutral700,
  );
  static const light = AppColorScheme(
    background: PrimitiveColors.neutral50,
    surface: PrimitiveColors.neutral0,
    surfaceRaised: PrimitiveColors.neutral0,
    surfaceSunken: PrimitiveColors.neutral100,
    surfaceOverlay: PrimitiveColors.color66121218,
    border: PrimitiveColors.color1A121218,
    borderStrong: PrimitiveColors.color33121218,
    divider: PrimitiveColors.color12121218,
    textPrimary: PrimitiveColors.colorFF16161E,
    textSecondary: PrimitiveColors.colorFF55556A,
    textTertiary: PrimitiveColors.colorFF666678,
    textOnAccent: PrimitiveColors.neutral0,
    textInverse: PrimitiveColors.colorFFF4F4F8,
    accent: PrimitiveColors.violet500,
    accentHover: PrimitiveColors.violet600,
    accentPressed: PrimitiveColors.violet700,
    accentSubtle: PrimitiveColors.color1A6B3FE7,
    accentOnSubtle: PrimitiveColors.violet700,
    income: PrimitiveColors.green500,
    expense: PrimitiveColors.colorFF16161E,
    transfer: PrimitiveColors.colorFF2B7FD0,
    savings: PrimitiveColors.colorFF148A94,
    stateNormal: PrimitiveColors.green500,
    stateAttention: PrimitiveColors.amber500,
    stateWarning: PrimitiveColors.colorFFCF8A00,
    stateOver: PrimitiveColors.red500,
    success: PrimitiveColors.green500,
    warning: PrimitiveColors.amber500,
    error: PrimitiveColors.red500,
    info: PrimitiveColors.colorFF2B7FD0,
    focusRing: PrimitiveColors.violet500,
    selectionTint: PrimitiveColors.color1F6B3FE7,
    skeletonBase: PrimitiveColors.neutral100,
    skeletonHighlight: PrimitiveColors.neutral50,
  );
  static const midnightGold = AppColorScheme(
    background: PrimitiveColors.colorFF0B0E14,
    surface: PrimitiveColors.colorFF141922,
    surfaceRaised: PrimitiveColors.colorFF1B222D,
    surfaceSunken: PrimitiveColors.colorFF0E131B,
    surfaceOverlay: PrimitiveColors.colorA3020408,
    border: PrimitiveColors.color24D8B85C,
    borderStrong: PrimitiveColors.color4DD8B85C,
    divider: PrimitiveColors.color0FFFFFFF,
    textPrimary: PrimitiveColors.colorFFF3EEE2,
    textSecondary: PrimitiveColors.colorFFAEB0A4,
    textTertiary: PrimitiveColors.colorFFA3A799,
    textOnAccent: PrimitiveColors.colorFF1A1405,
    textInverse: PrimitiveColors.colorFF16161E,
    accent: PrimitiveColors.gold400,
    accentHover: PrimitiveColors.gold300,
    accentPressed: PrimitiveColors.gold500,
    accentSubtle: PrimitiveColors.color24D9B85C,
    accentOnSubtle: PrimitiveColors.gold300,
    income: PrimitiveColors.colorFF45C58C,
    expense: PrimitiveColors.colorFFF3EEE2,
    transfer: PrimitiveColors.colorFF6FB4E0,
    savings: PrimitiveColors.colorFF4FC9B0,
    stateNormal: PrimitiveColors.colorFF45C58C,
    stateAttention: PrimitiveColors.colorFFE8C062,
    stateWarning: PrimitiveColors.colorFFE0A23A,
    stateOver: PrimitiveColors.colorFFE86A66,
    success: PrimitiveColors.colorFF45C58C,
    warning: PrimitiveColors.colorFFE0A23A,
    error: PrimitiveColors.colorFFE86A66,
    info: PrimitiveColors.colorFF6FB4E0,
    focusRing: PrimitiveColors.gold300,
    selectionTint: PrimitiveColors.color2ED9B85C,
    skeletonBase: PrimitiveColors.colorFF1B222D,
    skeletonHighlight: PrimitiveColors.colorFF242C38,
  );
  AppColorScheme lerp(AppColorScheme other, double t) => AppColorScheme(
    background: Color.lerp(background, other.background, t)!,
    surface: Color.lerp(surface, other.surface, t)!,
    surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
    surfaceSunken: Color.lerp(surfaceSunken, other.surfaceSunken, t)!,
    surfaceOverlay: Color.lerp(surfaceOverlay, other.surfaceOverlay, t)!,
    border: Color.lerp(border, other.border, t)!,
    borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
    divider: Color.lerp(divider, other.divider, t)!,
    textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
    textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
    textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
    textOnAccent: Color.lerp(textOnAccent, other.textOnAccent, t)!,
    textInverse: Color.lerp(textInverse, other.textInverse, t)!,
    accent: Color.lerp(accent, other.accent, t)!,
    accentHover: Color.lerp(accentHover, other.accentHover, t)!,
    accentPressed: Color.lerp(accentPressed, other.accentPressed, t)!,
    accentSubtle: Color.lerp(accentSubtle, other.accentSubtle, t)!,
    accentOnSubtle: Color.lerp(accentOnSubtle, other.accentOnSubtle, t)!,
    income: Color.lerp(income, other.income, t)!,
    expense: Color.lerp(expense, other.expense, t)!,
    transfer: Color.lerp(transfer, other.transfer, t)!,
    savings: Color.lerp(savings, other.savings, t)!,
    stateNormal: Color.lerp(stateNormal, other.stateNormal, t)!,
    stateAttention: Color.lerp(stateAttention, other.stateAttention, t)!,
    stateWarning: Color.lerp(stateWarning, other.stateWarning, t)!,
    stateOver: Color.lerp(stateOver, other.stateOver, t)!,
    success: Color.lerp(success, other.success, t)!,
    warning: Color.lerp(warning, other.warning, t)!,
    error: Color.lerp(error, other.error, t)!,
    info: Color.lerp(info, other.info, t)!,
    focusRing: Color.lerp(focusRing, other.focusRing, t)!,
    selectionTint: Color.lerp(selectionTint, other.selectionTint, t)!,
    skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
    skeletonHighlight: Color.lerp(
      skeletonHighlight,
      other.skeletonHighlight,
      t,
    )!,
  );
}
