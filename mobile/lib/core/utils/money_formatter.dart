import 'package:intl/intl.dart';

class MoneyFormatter {
  MoneyFormatter._();

  /// Formats an integer amount (VND) to string with currency symbol.
  /// Example: `500000` -> `500.000 ₫`
  static String format(dynamic amount, {String currencySymbol = '₫'}) {
    if (amount == null) return '0 $currencySymbol';

    num numericValue = 0;
    if (amount is num) {
      numericValue = amount;
    } else if (amount is BigInt) {
      numericValue = amount.toDouble();
    } else if (amount is String) {
      numericValue = num.tryParse(amount) ?? 0;
    }

    final formatter = NumberFormat('#,###', 'vi_VN');
    final formatted = formatter.format(numericValue);
    return '$formatted $currencySymbol';
  }

  /// Compact format for dashboard badges.
  /// Example: `15500000` -> `15.5 Tr`
  static String formatCompact(dynamic amount) {
    if (amount == null) return '0 ₫';

    double val = 0;
    if (amount is num) {
      val = amount.toDouble();
    } else if (amount is BigInt) {
      val = amount.toDouble();
    } else if (amount is String) {
      val = double.tryParse(amount) ?? 0;
    }

    if (val >= 1000000000) {
      return '${(val / 1000000000).toStringAsFixed(1)} Tỷ';
    } else if (val >= 1000000) {
      return '${(val / 1000000).toStringAsFixed(1)} Tr';
    } else if (val >= 1000) {
      return '${(val / 1000).toStringAsFixed(0)} k';
    }
    return '${val.toInt()} ₫';
  }
}
