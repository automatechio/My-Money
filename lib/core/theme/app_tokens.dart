// Flutter's Material API remains the UI framework for this application.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:rasid/core/theme/app_color_scheme.dart';

@immutable
class AppSpacing {
  const AppSpacing();
  double get space0 => 0;
  double get space3 => 12;
  double get space5 => 20;
  double get space10 => 40;
  double get space16 => 64;
  double get xs => 4;
  double get sm => 8;
  double get md => 16;
  double get lg => 24;
  double get xl => 32;
  double get xxl => 48;
  double get buttonSmall => 36;
  double get touchTarget => 48;
  double get buttonLarge => 56;
  double get iconSize => 24;
  double get borderWidth => 1;
  double get screen => md;
  double get card => md;
  double get section => lg;
}

@immutable
class AppRadii {
  const AppRadii();
  double get xs => 8;
  double get sm => 12;
  double get md => 16;
  double get lg => 20;
  double get xl => 28;
  double get full => 999;
}

@immutable
class AppElevation {
  const AppElevation(this.brightness) : _from = null, _to = null, _t = 0;
  const AppElevation._interpolated(this._from, this._to, this._t)
    : brightness = Brightness.dark;
  final Brightness brightness;
  final AppElevation? _from;
  final AppElevation? _to;
  final double _t;
  AppElevation lerp(AppElevation other, double t) =>
      AppElevation._interpolated(this, other, t);
  List<BoxShadow> get level0 => const [];
  List<BoxShadow> get level1 => _from != null
      ? BoxShadow.lerpList(_from.level1, _to!.level1, _t)!
      : brightness == Brightness.dark
      ? const [
          BoxShadow(
            color: Color(0x66000000),
            offset: Offset(0, 2),
            blurRadius: 8,
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x14121218),
            offset: Offset(0, 1),
            blurRadius: 3,
          ),
        ];
  List<BoxShadow> get level2 => _from != null
      ? BoxShadow.lerpList(_from.level2, _to!.level2, _t)!
      : brightness == Brightness.dark
      ? const [
          BoxShadow(
            color: Color(0x80000000),
            offset: Offset(0, 6),
            blurRadius: 20,
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x1A121218),
            offset: Offset(0, 4),
            blurRadius: 12,
          ),
        ];
  List<BoxShadow> get level3 => _from != null
      ? BoxShadow.lerpList(_from.level3, _to!.level3, _t)!
      : brightness == Brightness.dark
      ? const [
          BoxShadow(
            color: Color(0x8C000000),
            offset: Offset(0, 12),
            blurRadius: 32,
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x24121218),
            offset: Offset(0, 10),
            blurRadius: 28,
          ),
        ];
}

@immutable
class AppMotion {
  const AppMotion();
  Duration get instant => const Duration(milliseconds: 90);
  Duration get fast => const Duration(milliseconds: 160);
  Duration get base => const Duration(milliseconds: 240);
  Duration get medium => const Duration(milliseconds: 340);
  Duration get slow => const Duration(milliseconds: 520);
  Duration get deliberate => const Duration(milliseconds: 720);
  Duration get shimmer => const Duration(milliseconds: 1200);
  Curve get standard => const Cubic(0.2, 0, 0, 1);
  Curve get decelerate => const Cubic(0.05, 0.7, 0.1, 1);
  Curve get accelerate => const Cubic(0.3, 0, 1, 1);
}

class MotionConfig {
  const MotionConfig({
    required this.reducedMotion,
    this.motion = const AppMotion(),
  });
  factory MotionConfig.of(BuildContext context, {bool reducedMotion = false}) =>
      MotionConfig(
        reducedMotion: reducedMotion || MediaQuery.disableAnimationsOf(context),
      );
  final bool reducedMotion;
  final AppMotion motion;
  Duration duration(Duration normal) => reducedMotion ? motion.fast : normal;
  bool get enableLooping => !reducedMotion;
}

@immutable
class AppTextStyles {
  static const arabicFallback = ['Tajawal'];
  const AppTextStyles(this.color);
  final Color color;
  TextStyle _style(
    String family,
    double size,
    FontWeight weight,
    double height, {
    bool numeric = false,
    double? letterSpacing,
  }) => TextStyle(
    // Keep Latin glyphs (including 0–9) in the original style even in RTL.
    fontFamily: family,
    fontFamilyFallback: arabicFallback,
    fontSize: size,
    fontWeight: weight,
    height: height,
    color: color,
    letterSpacing: letterSpacing,
    fontFeatures: numeric ? const [FontFeature.tabularFigures()] : null,
  );
  TextStyle get displayXL =>
      _style('Space Grotesk', 40, FontWeight.w600, 1.1, numeric: true);
  TextStyle get displayL =>
      _style('Space Grotesk', 32, FontWeight.w600, 1.15, numeric: true);
  TextStyle get headingL => _style('Space Grotesk', 24, FontWeight.w600, 1.2);
  TextStyle get headingM => _style('Space Grotesk', 20, FontWeight.w600, 1.25);
  TextStyle get headingS => _style('Inter', 17, FontWeight.w600, 1.3);
  TextStyle get bodyL => _style('Inter', 16, FontWeight.w400, 1.4);
  TextStyle get bodyM => _style('Inter', 14, FontWeight.w400, 1.45);
  TextStyle get bodyS => _style('Inter', 13, FontWeight.w400, 1.45);
  TextStyle get label => _style('Inter', 13, FontWeight.w500, 1.3);
  TextStyle get caption => _style('Inter', 12, FontWeight.w400, 1.35);
  TextStyle get overline =>
      _style('Inter', 11, FontWeight.w600, 1.3, letterSpacing: .6);
  TextStyle get numericL =>
      _style('Inter', 28, FontWeight.w600, 1.1, numeric: true);
  TextStyle get numericM =>
      _style('Inter', 16, FontWeight.w500, 1.2, numeric: true);
  TextStyle get numericS =>
      _style('Inter', 13, FontWeight.w500, 1.2, numeric: true);
}

@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.color,
    required this.elevation,
    this.space = const AppSpacing(),
    this.radius = const AppRadii(),
    this.motion = const AppMotion(),
  });
  final AppColorScheme color;
  final AppSpacing space;
  final AppRadii radius;
  final AppElevation elevation;
  final AppMotion motion;
  AppTextStyles get text => AppTextStyles(color.textPrimary);
  @override
  AppTokens copyWith({
    AppColorScheme? color,
    AppSpacing? space,
    AppRadii? radius,
    AppElevation? elevation,
    AppMotion? motion,
  }) => AppTokens(
    color: color ?? this.color,
    space: space ?? this.space,
    radius: radius ?? this.radius,
    elevation: elevation ?? this.elevation,
    motion: motion ?? this.motion,
  );
  @override
  AppTokens lerp(covariant AppTokens? other, double t) {
    if (other == null) return this;
    return AppTokens(
      color: color.lerp(other.color, t),
      elevation: elevation.lerp(other.elevation, t),
      space: t < .5 ? space : other.space,
      radius: t < .5 ? radius : other.radius,
      motion: t < .5 ? motion : other.motion,
    );
  }
}
