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
    IconColorOption('#09735E', Color(0xff09735E)),
    IconColorOption('#167D98', Color(0xff167D98)),
    IconColorOption('#295AC3', Color(0xff295AC3)),
    IconColorOption('#5140B5', Color(0xff5140B5)),
    IconColorOption('#8034B0', Color(0xff8034B0)),
    IconColorOption('#AD3877', Color(0xffAD3877)),
    IconColorOption('#BD4047', Color(0xffBD4047)),
    IconColorOption('#C04B16', Color(0xffC04B16)),
    IconColorOption('#A97312', Color(0xffA97312)),
    IconColorOption('#608214', Color(0xff608214)),
    IconColorOption('#425870', Color(0xff425870)),
    IconColorOption('#654738', Color(0xff654738)),
    IconColorOption('#54D9BA', Color(0xff54D9BA)),
    IconColorOption('#51C7ED', Color(0xff51C7ED)),
    IconColorOption('#79A8FF', Color(0xff79A8FF)),
    IconColorOption('#A898FF', Color(0xffA898FF)),
    IconColorOption('#D292F8', Color(0xffD292F8)),
    IconColorOption('#F785CA', Color(0xffF785CA)),
    IconColorOption('#FF9389', Color(0xffFF9389)),
    IconColorOption('#FFA05C', Color(0xffFFA05C)),
    IconColorOption('#EAC344', Color(0xffEAC344)),
    IconColorOption('#AAD767', Color(0xffAAD767)),
    IconColorOption('#A4B6C8', Color(0xffA4B6C8)),
    IconColorOption('#D5AB96', Color(0xffD5AB96)),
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
