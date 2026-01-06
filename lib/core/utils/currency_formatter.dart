import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

/// Currency formatting utilities
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _currencyFormat = NumberFormat.currency(
    symbol: AppConstants.defaultCurrencySymbol,
    decimalDigits: 2,
  );

  static final NumberFormat _compactFormat = NumberFormat.compact();

  /// Format amount as "Rs 1,234.56"
  static String format(double amount) {
    return _currencyFormat.format(amount);
  }

  /// Format amount as "Rs 1.2K" for large numbers
  static String formatCompact(double amount) {
    return '${AppConstants.defaultCurrencySymbol} ${_compactFormat.format(amount)}';
  }

  /// Format amount with sign (+ for positive, - for negative)
  static String formatWithSign(double amount) {
    final formatted = format(amount.abs());
    if (amount > 0) {
      return '+$formatted';
    } else if (amount < 0) {
      return '-$formatted';
    }
    return formatted;
  }

  /// Parse currency string to double
  static double? parse(String value) {
    try {
      // Remove currency symbol and whitespace
      final cleaned = value
          .replaceAll(AppConstants.defaultCurrencySymbol, '')
          .replaceAll(',', '')
          .trim();
      return double.tryParse(cleaned);
    } catch (e) {
      return null;
    }
  }

  /// Check if amount is valid (greater than 0)
  static bool isValidAmount(double amount) {
    return amount > 0;
  }
}
