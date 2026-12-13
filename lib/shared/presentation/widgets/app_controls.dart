// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/shared/presentation/widgets/press_feedback.dart';

AppTokens _tokens(BuildContext context) =>
    Theme.of(context).extension<AppTokens>()!;

enum AppButtonVariant { primary, secondary, tonal, ghost, danger }

enum AppButtonSize { small, medium, large }

/// A labelled action. The variant selects its appearance; loading disables taps.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.isSuccess = false,
    this.isFullWidth = false,
    super.key,
  });
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool isSuccess;
  final bool isFullWidth;
  @override
  Widget build(BuildContext context) {
    final t = _tokens(context);
    final (background, foreground) = switch (variant) {
      AppButtonVariant.primary => (t.color.accent, t.color.textOnAccent),
      AppButtonVariant.secondary => (
        t.color.surfaceRaised,
        t.color.textPrimary,
      ),
      AppButtonVariant.tonal => (t.color.accentSubtle, t.color.accentOnSubtle),
      AppButtonVariant.ghost => (Colors.transparent, t.color.accentOnSubtle),
      AppButtonVariant.danger => (t.color.error, t.color.textInverse),
    };
    final height = switch (size) {
      AppButtonSize.small => t.space.buttonSmall,
      AppButtonSize.medium => t.space.touchTarget,
      AppButtonSize.large => t.space.buttonLarge,
    };
    return PressFeedback(
      enabled: onPressed != null && !isLoading && !isSuccess,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: t.space.touchTarget,
          minWidth: isFullWidth ? double.infinity : 0,
        ),
        child: TextButton(
          onPressed: isLoading || isSuccess ? null : onPressed,
          style:
              TextButton.styleFrom(
                backgroundColor: background,
                foregroundColor: foreground,
                minimumSize: Size(0, height),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(t.radius.sm),
                ),
                textStyle: t.text.label,
              ).copyWith(
                overlayColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.pressed) ||
                      states.contains(WidgetState.hovered) ||
                      states.contains(WidgetState.focused)) {
                    return t.color.selectionTint;
                  }
                  return Colors.transparent;
                }),
                side: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.focused)
                      ? BorderSide(
                          color: t.color.focusRing,
                          width: t.space.borderWidth * 2,
                        )
                      : BorderSide.none,
                ),
              ),
          child: isSuccess
              ? Icon(Icons.check, color: t.color.success)
              : isLoading
              ? SizedBox.square(
                  dimension: t.space.iconSize,
                  child: CircularProgressIndicator(
                    value: MotionConfig.of(context).reducedMotion ? .75 : null,
                    strokeWidth: t.space.borderWidth * 2,
                    color: foreground,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (leadingIcon != null) ...[
                      Icon(leadingIcon),
                      SizedBox(width: t.space.sm),
                    ],
                    Flexible(child: Text(label, textAlign: TextAlign.center)),
                    if (trailingIcon != null) ...[
                      SizedBox(width: t.space.sm),
                      Icon(trailingIcon),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

/// A circular icon action with a mandatory screen-reader label; null disables it.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.badge = false,
    super.key,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool badge;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    button: true,
    enabled: onPressed != null,
    onTap: onPressed,
    child: ExcludeSemantics(
      child: IconButton(
        icon: Badge(isLabelVisible: badge, child: Icon(icon)),
        tooltip: label,
        onPressed: onPressed,
        constraints: BoxConstraints(
          minWidth: _tokens(context).space.touchTarget,
          minHeight: _tokens(context).space.touchTarget,
        ),
      ),
    ),
  );
}

/// A themed surface with optional tap action and directional content padding.
class AppCard extends StatelessWidget {
  const AppCard({required this.child, this.onTap, super.key});
  final Widget child;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final t = _tokens(context);
    return PressFeedback(
      enabled: onTap != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.color.surface,
          borderRadius: BorderRadius.circular(t.radius.md),
          boxShadow: t.elevation.level1,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(t.radius.md),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsetsDirectional.all(t.space.card),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// A labelled form field. Error and disabled states are supplied by the caller.
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.label,
    this.controller,
    this.helper,
    this.error,
    this.enabled = true,
    this.leading,
    this.trailing,
    super.key,
  });
  final String label;
  final TextEditingController? controller;
  final String? helper;
  final String? error;
  final bool enabled;
  final Widget? leading;
  final Widget? trailing;
  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(vsync: this);
  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.error != null &&
        widget.error != oldWidget.error &&
        !MotionConfig.of(context).reducedMotion) {
      _shake.duration = _tokens(context).motion.fast;
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shake,
    builder: (context, child) => Transform.translate(
      offset: Offset(
        _shake.isAnimating
            ? math.sin(_shake.value * math.pi * 4) * _tokens(context).space.xs
            : 0,
        0,
      ),
      child: child,
    ),
    child: TextField(
      controller: widget.controller,
      enabled: widget.enabled,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helper,
        errorText: widget.error,
        prefixIcon: widget.leading,
        suffixIcon: widget.trailing,
      ),
    ),
  );
}

/// An overline section title with an optional action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({required this.title, this.action, super.key});
  final String title;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(title, style: _tokens(context).text.overline)),
      ?action,
    ],
  );
}

/// A status label paired with an icon, so state does not rely on color alone.
class StatePill extends StatelessWidget {
  const StatePill({
    required this.label,
    required this.icon,
    required this.color,
    super.key,
  });
  final String label;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final t = _tokens(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.color.surfaceRaised,
        borderRadius: BorderRadius.circular(t.radius.full),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: t.space.sm,
          vertical: t.space.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: t.space.md),
            SizedBox(width: t.space.xs),
            Text(label, style: t.text.label.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

/// A typed single-selection toggle. A null callback disables changes.
class SegmentedToggle<T> extends StatelessWidget {
  const SegmentedToggle({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });
  final Map<T, String> options;
  final T value;
  final ValueChanged<T>? onChanged;
  @override
  Widget build(BuildContext context) {
    final t = _tokens(context);
    final values = options.keys.toList();
    assert(values.isNotEmpty && values.contains(value));
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth / values.length;
        return SizedBox(
          height: t.space.touchTarget,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.color.surfaceSunken,
                    borderRadius: BorderRadius.circular(t.radius.sm),
                  ),
                ),
              ),
              AnimatedPositionedDirectional(
                start: width * values.indexOf(value),
                top: 0,
                bottom: 0,
                width: width,
                duration: MotionConfig.of(context).duration(t.motion.base),
                curve: t.motion.standard,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.color.selectionTint,
                    borderRadius: BorderRadius.circular(t.radius.sm),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final option in options.entries)
                    Expanded(
                      child: Semantics(
                        selected: option.key == value,
                        button: true,
                        child: TextButton(
                          onPressed: onChanged == null
                              ? null
                              : () => onChanged!(option.key),
                          child: Text(option.value),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
