// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rasid/core/constants/app_constants.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/ledger_strings.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/shared/presentation/widgets/press_feedback.dart';

class AmountKeypad extends StatefulWidget {
  const AmountKeypad({
    required this.onChanged,
    this.initial = Money.zero,
    this.enabled = true,
    this.error,
    this.currencyCode = AppConstants.defaultCurrency,
    super.key,
  });
  final ValueChanged<Money> onChanged;
  final Money initial;
  final bool enabled;
  final String? error;
  final String currencyCode;
  @override
  State<AmountKeypad> createState() => _AmountKeypadState();
}

class _AmountKeypadState extends State<AmountKeypad> {
  late String digits;
  @override
  void initState() {
    super.initState();
    final raw = widget.initial.value.toString().padLeft(3, '0');
    digits = widget.initial.isZero
        ? ''
        : '${raw.substring(0, raw.length - 2)}.${raw.substring(raw.length - 2)}';
  }

  void input(String key) {
    if (!widget.enabled) return;
    final next = switch (key) {
      'clear' => '',
      'back' => digits.isEmpty ? '' : digits.substring(0, digits.length - 1),
      '.' =>
        digits.contains('.')
            ? digits
            : digits.isEmpty
            ? '0.'
            : '$digits.',
      _ => digits == '0' ? key : '$digits$key',
    };
    if (next == digits) return;
    final parsed = Money.parse(
      next.isEmpty
          ? '0'
          : next.endsWith('.')
          ? '${next}0'
          : next,
    );
    if (parsed is! Success<Money>) return;
    setState(() => digits = next);
    widget.onChanged(parsed.value);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          key: ValueKey(widget.error),
          duration: t.motion.medium,
          tween: Tween(begin: 0, end: 1),
          builder: (context, x, child) => Transform.translate(
            offset: Offset(
              widget.error == null || MotionConfig.of(context).reducedMotion
                  ? 0
                  : math.sin(x * math.pi * 4) * t.space.sm,
              0,
            ),
            child: child,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              Language.digits(
                '${digits.isEmpty ? '0' : digits} ${widget.currencyCode.tr}',
              ),
              style: t.text.displayL,
            ),
          ),
        ),
        if (widget.error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              widget.error!,
              style: t.text.bodyM.copyWith(color: t.color.error),
            ),
          ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              for (final row in const [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
                ['.', '0', 'back'],
              ])
                Row(
                  children: [
                    for (final key in row)
                      Expanded(
                        child: PressFeedback(
                          enabled: widget.enabled,
                          child: SizedBox(
                            height: t.space.buttonLarge,
                            child: TextButton(
                              autofocus: key == '1',
                              key: ValueKey('keypad-$key'),
                              onPressed: widget.enabled
                                  ? () => input(key)
                                  : null,
                              onLongPress: widget.enabled && key == 'back'
                                  ? () => input('clear')
                                  : null,
                              child: key == 'back'
                                  ? Icon(
                                      Icons.backspace_outlined,
                                      semanticLabel: LedgerStrings.backspace.tr,
                                    )
                                  : Text(
                                      Language.digits(key),
                                      style: t.text.headingM,
                                    ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
