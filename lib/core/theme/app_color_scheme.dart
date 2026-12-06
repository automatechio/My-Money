// Flutter's Material API remains the UI framework for this application.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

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
  static const dark = AppColorScheme(
    background: Color(0xFF0C0C11),
    surface: Color(0xFF181820),
    surfaceRaised: Color(0xFF1E1E28),
    surfaceSunken: Color(0xFF121218),
    surfaceOverlay: Color(0x99000000),
    border: Color(0x14FFFFFF),
    borderStrong: Color(0x29FFFFFF),
    divider: Color(0x0FFFFFFF),
    textPrimary: Color(0xFFF4F4F8),
    textSecondary: Color(0xFFA9A9B8),
    textTertiary: Color(0xFF9999A9),
    textOnAccent: Color(0xFFFFFFFF),
    textInverse: Color(0xFF16161E),
    accent: Color(0xFF6B3FE7),
    accentHover: Color(0xFF8E6BEF),
    accentPressed: Color(0xFF5A32C9),
    accentSubtle: Color(0x296B3FE7),
    accentOnSubtle: Color(0xFFB9A3F5),
    income: Color(0xFF35C98A),
    expense: Color(0xFFF4F4F8),
    transfer: Color(0xFF4CA7F5),
    savings: Color(0xFF2FB8C4),
    stateNormal: Color(0xFF35C98A),
    stateAttention: Color(0xFFF0B64B),
    stateWarning: Color(0xFFE8A317),
    stateOver: Color(0xFFE5484D),
    success: Color(0xFF35C98A),
    warning: Color(0xFFE8A317),
    error: Color(0xFFE5484D),
    info: Color(0xFF4CA7F5),
    focusRing: Color(0xFF8E6BEF),
    selectionTint: Color(0x336B3FE7),
    skeletonBase: Color(0xFF1E1E28),
    skeletonHighlight: Color(0xFF2E2E3A),
  );
  static const light = AppColorScheme(
    background: Color(0xFFF7F7FB),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFECECF3),
    surfaceOverlay: Color(0x66121218),
    border: Color(0x1A121218),
    borderStrong: Color(0x33121218),
    divider: Color(0x12121218),
    textPrimary: Color(0xFF16161E),
    textSecondary: Color(0xFF55556A),
    textTertiary: Color(0xFF666678),
    textOnAccent: Color(0xFFFFFFFF),
    textInverse: Color(0xFFF4F4F8),
    accent: Color(0xFF6B3FE7),
    accentHover: Color(0xFF5A32C9),
    accentPressed: Color(0xFF47269E),
    accentSubtle: Color(0x1A6B3FE7),
    accentOnSubtle: Color(0xFF47269E),
    income: Color(0xFF1FA971),
    expense: Color(0xFF16161E),
    transfer: Color(0xFF2B7FD0),
    savings: Color(0xFF148A94),
    stateNormal: Color(0xFF1FA971),
    stateAttention: Color(0xFFE8A317),
    stateWarning: Color(0xFFCF8A00),
    stateOver: Color(0xFFE5484D),
    success: Color(0xFF1FA971),
    warning: Color(0xFFE8A317),
    error: Color(0xFFE5484D),
    info: Color(0xFF2B7FD0),
    focusRing: Color(0xFF6B3FE7),
    selectionTint: Color(0x1F6B3FE7),
    skeletonBase: Color(0xFFECECF3),
    skeletonHighlight: Color(0xFFF7F7FB),
  );
  static const midnightGold = AppColorScheme(
    background: Color(0xFF0B0E14),
    surface: Color(0xFF141922),
    surfaceRaised: Color(0xFF1B222D),
    surfaceSunken: Color(0xFF0E131B),
    surfaceOverlay: Color(0xA3020408),
    border: Color(0x24D8B85C),
    borderStrong: Color(0x4DD8B85C),
    divider: Color(0x0FFFFFFF),
    textPrimary: Color(0xFFF3EEE2),
    textSecondary: Color(0xFFAEB0A4),
    textTertiary: Color(0xFFA3A799),
    textOnAccent: Color(0xFF1A1405),
    textInverse: Color(0xFF16161E),
    accent: Color(0xFFD9B85C),
    accentHover: Color(0xFFE8D28A),
    accentPressed: Color(0xFFC79A3B),
    accentSubtle: Color(0x24D9B85C),
    accentOnSubtle: Color(0xFFE8D28A),
    income: Color(0xFF45C58C),
    expense: Color(0xFFF3EEE2),
    transfer: Color(0xFF6FB4E0),
    savings: Color(0xFF4FC9B0),
    stateNormal: Color(0xFF45C58C),
    stateAttention: Color(0xFFE8C062),
    stateWarning: Color(0xFFE0A23A),
    stateOver: Color(0xFFE86A66),
    success: Color(0xFF45C58C),
    warning: Color(0xFFE0A23A),
    error: Color(0xFFE86A66),
    info: Color(0xFF6FB4E0),
    focusRing: Color(0xFFE8D28A),
    selectionTint: Color(0x2ED9B85C),
    skeletonBase: Color(0xFF1B222D),
    skeletonHighlight: Color(0xFF242C38),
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
