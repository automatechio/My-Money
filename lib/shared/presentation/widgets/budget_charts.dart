// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:rasid/core/privacy_scope.dart';
import 'package:rasid/core/theme/app_tokens.dart';

class ProgressBarWithPace extends StatelessWidget {
  const ProgressBarWithPace({
    required this.progressBp,
    required this.elapsedBp,
    required this.label,
    super.key,
  });
  final int progressBp, elapsedBp;
  final String label;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    if (PrivacyScope.hidden(context)) return const SizedBox.shrink();
    return Semantics(
      label: label,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progressBp / 10000),
        duration: MotionConfig.of(context).duration(t.motion.medium),
        builder: (context, v, _) => CustomPaint(
          size: Size(double.infinity, t.space.md),
          painter: _Bar(
            v,
            elapsedBp / 10000,
            Directionality.of(context) == TextDirection.rtl,
            t,
          ),
        ),
      ),
    );
  }
}

class _Bar extends CustomPainter {
  _Bar(this.value, this.pace, this.rtl, this.t);
  final double value, pace;
  final bool rtl;
  final AppTokens t;
  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final w = size.width, h = size.height;
    final p = Paint()..color = t.color.surfaceRaised;
    canvas.clipRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(h / 2)),
    );
    canvas.drawPaint(p);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w * value.clamp(0, 1), h),
      p
        ..color = value > 1
            ? t.color.error
            : value >= .8
            ? t.color.warning
            : t.color.accent,
    );
    if (value > 1) {
      canvas.save();
      canvas.clipRect(Rect.fromLTRB(w / value, 0, w, h));
      p
        ..color = t.color.textOnAccent
        ..strokeWidth = t.space.borderWidth * 2;
      for (double x = 0; x < w + h; x += t.space.sm) {
        canvas.drawLine(Offset(x, 0), Offset(x - h, h), p);
      }
      canvas.restore();
    }
    final x = w * pace.clamp(0, 1);
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, h),
      p
        ..color = t.color.textPrimary
        ..strokeWidth = t.space.borderWidth * 2,
    );
  }

  @override
  bool shouldRepaint(_Bar old) =>
      old.value != value || old.pace != pace || old.rtl != rtl || old.t != t;
}

class BudgetDonut extends StatelessWidget {
  const BudgetDonut({
    required this.weights,
    required this.colors,
    required this.label,
    this.onTap,
    super.key,
  });
  final List<int> weights;
  final List<Color> colors;
  final String label;
  final ValueChanged<int>? onTap;
  @override
  Widget build(BuildContext context) {
    if (PrivacyScope.hidden(context)) return const SizedBox.shrink();
    final t = Theme.of(context).extension<AppTokens>()!;
    final sum = weights.fold<BigInt>(
      BigInt.zero,
      (s, v) => s + BigInt.from(math.max(0, v)),
    );
    final arcs = [
      for (final v in weights)
        sum == BigInt.zero
            ? 0.0
            : BigInt.from(math.max(0, v)) / sum * math.pi * 2,
    ];
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final side = t.space.space16 * 3;
    return Semantics(
      label: label,
      child: Center(
        child: SizedBox.square(
          dimension: side,
          child: LayoutBuilder(
            builder: (context, box) => GestureDetector(
              onTapUp: onTap == null
                  ? null
                  : (event) {
                      final pos =
                          event.localPosition - box.biggest.center(Offset.zero);
                      final r = box.biggest.shortestSide / 2;
                      if (pos.distance < r * .6 || pos.distance > r) return;
                      var angle =
                          (math.atan2(pos.dx * (rtl ? -1 : 1), -pos.dy)) %
                          (2 * math.pi);
                      for (final (i, a) in arcs.indexed) {
                        if (angle < a) {
                          onTap!(i);
                          return;
                        }
                        angle -= a;
                      }
                    },
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: MotionConfig.of(context).duration(t.motion.medium),
                builder: (context, v, _) => CustomPaint(
                  painter: _Ring(arcs, colors, v, rtl, t.color.surfaceRaised),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Ring extends CustomPainter {
  _Ring(this.arcs, this.colors, this.v, this.rtl, this.track);
  final List<double> arcs;
  final List<Color> colors;
  final double v;
  final bool rtl;
  final Color track;
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide * .4;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: r);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * .5
      ..color = track;
    canvas.drawOval(rect, p);
    var start = -math.pi / 2;
    for (final (i, a) in arcs.indexed) {
      final sweep = a * v * (rtl ? -1 : 1);
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        p..color = i < colors.length ? colors[i] : track,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.v != v ||
      old.rtl != rtl ||
      old.track != track ||
      !listEquals(old.colors, colors) ||
      !listEquals(old.arcs, arcs);
}
