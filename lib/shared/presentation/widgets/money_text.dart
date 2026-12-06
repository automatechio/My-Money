// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:rasid/core/constants/app_constants.dart';
import 'package:rasid/core/formatting/money_formatter.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/theme/app_tokens.dart';

/// Displays a formatted exact amount. Privacy replaces the entire value.
class MoneyText extends StatelessWidget {
  const MoneyText({
    required this.money,
    this.style,
    this.showSign = false,
    this.showCurrency = true,
    this.colorBySign = false,
    this.obscured = false,
    super.key,
  });
  final Money money;
  final TextStyle? style;
  final bool showSign, showCurrency, colorBySign, obscured;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final locale = Localizations.localeOf(context).toString();
    final value = MoneyFormatter(locale: locale)
        .format(
          money,
          currencyCode: showCurrency ? AppConstants.defaultCurrency : '',
          obscured: obscured,
        )
        .trimRight();
    final prefix = showSign && !obscured && !money.isNegative && !money.isZero
        ? '+'
        : '';
    return Text(
      '$prefix$value',
      style: (style ?? t.text.numericM).copyWith(
        color: colorBySign
            ? (money.isNegative ? t.color.expense : t.color.income)
            : null,
      ),
    );
  }
}

/// Animates exact formatted amounts when they change, including in privacy mode.
class AnimatedMoneyText extends StatelessWidget {
  const AnimatedMoneyText({
    required this.money,
    this.style,
    this.showSign = false,
    this.showCurrency = true,
    this.colorBySign = false,
    this.obscured = false,
    super.key,
  });
  final Money money;
  final TextStyle? style;
  final bool showSign, showCurrency, colorBySign, obscured;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final motion = MotionConfig.of(context);
    return AnimatedSwitcher(
      key: ValueKey(obscured),
      duration: motion.duration(t.motion.medium),
      transitionBuilder: (child, animation) {
        final fade = FadeTransition(opacity: animation, child: child);
        if (motion.reducedMotion) return fade;
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, .2),
            end: Offset.zero,
          ).animate(animation),
          child: fade,
        );
      },
      child: MoneyText(
        key: ValueKey((
          obscured ? null : money.value,
          obscured,
          showCurrency,
          showSign,
        )),
        money: money,
        style: style,
        showSign: showSign,
        showCurrency: showCurrency,
        colorBySign: colorBySign,
        obscured: obscured,
      ),
    );
  }
}
