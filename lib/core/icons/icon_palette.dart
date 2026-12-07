// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/theme/primitive_colors.dart';

/// A named colour with a stable, opaque #RRGGBB representation.
final class IconColorOption {
  const IconColorOption(this.label, this.color);
  final String label;
  final Color color;
  String get hex =>
      '#${(color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

abstract final class IconPalette {
  static const options = <IconColorOption>[
    IconColorOption(AppStrings.colorViolet, PrimitiveColors.violet500),
    IconColorOption(AppStrings.colorBlue, PrimitiveColors.blue400),
    IconColorOption(AppStrings.colorTeal, PrimitiveColors.teal400),
    IconColorOption(AppStrings.colorGreen, PrimitiveColors.green500),
    IconColorOption(AppStrings.colorAmber, PrimitiveColors.amber400),
    IconColorOption(AppStrings.colorRed, PrimitiveColors.red500),
    IconColorOption(AppStrings.colorGold, PrimitiveColors.gold400),
    IconColorOption(AppStrings.colorNeutral, PrimitiveColors.colorFF666678),
  ];

  /// Preserves legacy six-digit colours for preview; invalid values use the theme accent.
  static Color resolve(String hex, Color fallback) {
    if (!RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex)) return fallback;
    return Color(0xff000000 | int.parse(hex.substring(1), radix: 16));
  }

  static Color foreground(Color background) =>
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark
      ? PrimitiveColors.neutral0
      : PrimitiveColors.neutral950;
}
