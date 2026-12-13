import 'package:flutter/widgets.dart';
import 'package:rasid/core/theme/app_tokens.dart';

/// Scales a pressable surface while the pointer is down and honors reduced motion.
class PressFeedback extends StatefulWidget {
  const PressFeedback({required this.enabled, required this.child, super.key});
  final bool enabled;
  final Widget child;
  @override
  State<PressFeedback> createState() => _PressFeedbackState();
}

class _PressFeedbackState extends State<PressFeedback> {
  bool pressed = false;
  @override
  void didUpdateWidget(PressFeedback oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) pressed = false;
  }

  @override
  Widget build(BuildContext context) {
    final motion = MotionConfig.of(context);
    return Listener(
      onPointerDown: (_) {
        if (mounted && widget.enabled) setState(() => pressed = true);
      },
      onPointerUp: (_) {
        if (mounted && pressed) setState(() => pressed = false);
      },
      onPointerCancel: (_) {
        if (mounted && pressed) setState(() => pressed = false);
      },
      child: AnimatedScale(
        scale: pressed && !motion.reducedMotion ? .97 : 1,
        duration: motion.duration(motion.motion.fast),
        curve: motion.motion.standard,
        child: widget.child,
      ),
    );
  }
}
