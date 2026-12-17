import 'package:intl/intl.dart';
import 'package:rasid/core/constants/app_constants.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/strings/app_strings.dart';
import 'package:rasid/core/strings/locale.dart';

final class MoneyFormatter {
  MoneyFormatter({String? locale})
    : _whole = NumberFormat.decimalPattern(
        locale ?? (Language.arabic && Language.eastern ? 'ar_EG' : 'en'),
      ),
      _fraction = NumberFormat(
        '00',
        locale ?? (Language.arabic && Language.eastern ? 'ar_EG' : 'en'),
      );

  final NumberFormat _whole;
  final NumberFormat _fraction;

  String format(
    Money money, {
    String currencyCode = AppConstants.defaultCurrency,
    bool obscured = false,
  }) {
    currencyCode = currencyCode.tr;
    if (obscured) return '${AppStrings.obscuredAmount} $currencyCode';
    final magnitude = BigInt.from(money.value).abs();
    final scale = BigInt.from(100);
    final whole = _whole.format((magnitude ~/ scale).toInt());
    final fraction = _fraction.format((magnitude % scale).toInt());
    final sign = money.isNegative ? _whole.symbols.MINUS_SIGN : '';
    return '$sign$whole${_whole.symbols.DECIMAL_SEP}$fraction $currencyCode';
  }
}
