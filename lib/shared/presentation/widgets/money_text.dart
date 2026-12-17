// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:rasid/core/constants/app_constants.dart';
import 'package:rasid/core/formatting/money_formatter.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/privacy_scope.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_tokens.dart';

/// Displays a formatted exact amount. Privacy replaces the entire value.
class MoneyText extends StatelessWidget {
  const MoneyText({
    required this.money,
    this.style,
    this.showSign = false,
    this.showCurrency = true,
    this.currencyCode = AppConstants.defaultCurrency,
    this.colorBySign = false,
    this.obscured = false,
    super.key,
  });
  final Money money;
  final TextStyle? style;
  final String currencyCode;
  final bool showSign, showCurrency, colorBySign, obscured;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final obscured = this.obscured || PrivacyScope.hidden(context);
    final locale = Localizations.localeOf(context).toString();
    final value = MoneyFormatter(locale: Language.arabic ? null : locale)
        .format(
          money,
          currencyCode: showCurrency ? currencyCode : '',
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
    this.currencyCode = AppConstants.defaultCurrency,
    this.colorBySign = false,
    this.obscured = false,
    super.key,
  });
  final Money money;
  final TextStyle? style;
  final String currencyCode;
  final bool showSign, showCurrency, colorBySign, obscured;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokens>()!;
    final motion = MotionConfig.of(context);
    final obscured = this.obscured || PrivacyScope.hidden(context);
    final locale = Localizations.localeOf(context).toString();
    final formatted = MoneyFormatter(locale: Language.arabic ? null : locale)
        .format(
          money,
          currencyCode: showCurrency ? currencyCode : '',
          obscured: obscured,
        )
        .trimRight();
    final value = showSign && !obscured && !money.isNegative && !money.isZero
        ? '+$formatted'
        : formatted;
    final effectiveStyle = (style ?? t.text.numericM).copyWith(
      color: colorBySign
          ? (money.isNegative ? t.color.expense : t.color.income)
          : null,
    );
    if (obscured) {
      return Text(value, key: const ValueKey('hidden'), style: effectiveStyle);
    }
    // Keep the complete number in one bidi run. Individual RTL children
    // reverse the digits and break joining in the currency abbreviation.
    if (Directionality.of(context) == TextDirection.rtl) {
      return Semantics(
        label: value,
        child: ExcludeSemantics(
          child: AnimatedSwitcher(
            duration: motion.duration(t.motion.medium),
            child: Text(value, key: ValueKey(value), style: effectiveStyle),
          ),
        ),
      );
    }
    return Semantics(
      label: value,
      child: ExcludeSemantics(
        child: Wrap(
          key: const ValueKey('visible'),
          children: [
            for (final (index, character) in value.split('').indexed)
              AnimatedSwitcher(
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
                child: Text(
                  character,
                  key: ValueKey('$index:$character'),
                  style: effectiveStyle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
