import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Formatter and parser utilities for Indonesian Rupiah (IDR).
/// Follows the rule: Money is strictly an integer representing whole rupiah.
abstract final class CurrencyFormatter {
  static final NumberFormat _numberFormat = NumberFormat('#,##0', 'id_ID');

  /// Formats an integer [amount] to Indonesian Rupiah.
  /// Example: `50000` -> `Rp 50.000` (or `50.000` if [includeSymbol] is false).
  static String format(int amount, {bool includeSymbol = true}) {
    final formatted = _numberFormat.format(amount.abs());
    final isNegative = amount < 0;

    if (includeSymbol) {
      return isNegative ? '-Rp $formatted' : 'Rp $formatted';
    }
    return isNegative ? '-$formatted' : formatted;
  }

  /// Formats an integer [amount] compactly for charts and compact UI badges.
  /// Examples:
  /// - `500` -> `Rp 500`
  /// - `50000` -> `Rp 50 rb`
  /// - `1500000` -> `Rp 1,5 jt`
  /// - `2000000000` -> `Rp 2 M`
  static String formatCompact(int amount, {bool includeSymbol = true}) {
    final absAmount = amount.abs();
    final isNegative = amount < 0;
    final prefix = isNegative ? '-Rp ' : 'Rp ';
    final plainPrefix = isNegative ? '-' : '';

    String valueStr;
    if (absAmount >= 1000000000) {
      valueStr = '${_formatCompactNumber(absAmount / 1000000000)} M';
    } else if (absAmount >= 1000000) {
      valueStr = '${_formatCompactNumber(absAmount / 1000000)} jt';
    } else if (absAmount >= 1000) {
      valueStr = '${_formatCompactNumber(absAmount / 1000)} rb';
    } else {
      valueStr = absAmount.toString();
    }

    return includeSymbol ? '$prefix$valueStr' : '$plainPrefix$valueStr';
  }

  static String _formatCompactNumber(double value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    }
    // Round to 1 decimal place with comma separator
    final fixed = value.toStringAsFixed(1);
    return fixed.replaceAll('.', ',');
  }

  /// Parses a string representation of IDR into an integer (whole rupiah).
  ///
  /// Supported formats:
  /// - Unformatted digits: `50000`, `0`
  /// - Grouped thousands: `50.000`, `1.500.000` (or `1,500,000`)
  /// - With currency prefix: `Rp 50.000`, `Rp. 50000`, `IDR 50.000` (case-insensitive)
  /// - With optional decimal cents: `50.000,00`, `Rp 50.000,00`, `50000.00`
  /// - Negative amounts: `-Rp 50.000`, `-50.000`
  ///
  /// Rejects malformed strings with embedded text or invalid grouping (e.g. `Order 123 Rp 500`, `abc`).
  /// Returns `null` if the input is not a valid currency string.
  static int? tryParse(String? input) {
    if (input == null) return null;
    var str = input.trim();
    if (str.isEmpty) return null;

    // 1. Detect and strip negative sign
    var isNegative = false;
    if (str.startsWith('-')) {
      isNegative = true;
      str = str.substring(1).trim();
    } else if (str.startsWith('(') && str.endsWith(')')) {
      isNegative = true;
      str = str.substring(1, str.length - 1).trim();
    }

    // 2. Strip optional currency symbol (Rp, Rp., IDR - case-insensitive)
    final prefixMatch =
        RegExp(r'^(?:rp\.?|idr)\s*', caseSensitive: false).firstMatch(str);
    if (prefixMatch != null) {
      str = str.substring(prefixMatch.end).trim();
    }

    if (str.isEmpty) return null;

    // 3. Strip trailing decimal cents:
    // Indonesian standard decimal is comma: `,00`, `,50`, `,0`
    // Electronic payment / gateway outputs often have `.00`
    if (RegExp(r',\d{1,2}$').hasMatch(str)) {
      str = str.substring(0, str.lastIndexOf(','));
    } else if (RegExp(r'\.00$').hasMatch(str)) {
      str = str.substring(0, str.lastIndexOf('.'));
    }

    if (str.isEmpty) return null;

    // 4. Validate number format:
    // Format A: Plain digits: e.g. `50000`
    // Format B: Dot-separated thousands: e.g. `50.000`, `1.500.000`
    // Format C: Comma-separated thousands: e.g. `50,000`, `1,500,000`
    final isPlainDigits = RegExp(r'^\d+$').hasMatch(str);
    final isDotGrouped = RegExp(r'^\d{1,3}(?:\.\d{3})+$').hasMatch(str);
    final isCommaGrouped = RegExp(r'^\d{1,3}(?:,\d{3})+$').hasMatch(str);

    if (!isPlainDigits && !isDotGrouped && !isCommaGrouped) {
      return null;
    }

    // 5. Strip separators and parse
    final cleanDigits = str.replaceAll('.', '').replaceAll(',', '');
    final value = int.tryParse(cleanDigits);
    if (value == null) return null;

    return isNegative ? -value : value;
  }

  /// Parses a string representation into an integer, falling back to [defaultValue].
  static int parse(String input, {int defaultValue = 0}) {
    return tryParse(input) ?? defaultValue;
  }

  /// Validates whether [input] represents a valid positive amount (> 0).
  static bool isValidAmount(String? input) {
    final parsed = tryParse(input);
    return parsed != null && parsed > 0;
  }
}

/// A [TextInputFormatter] that formats numeric inputs with Indonesian thousand separators as the user types.
class CurrencyInputFormatter extends TextInputFormatter {
  const CurrencyInputFormatter({this.maxDigits = 12});

  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final cleanDigits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanDigits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final truncated = cleanDigits.length > maxDigits
        ? cleanDigits.substring(0, maxDigits)
        : cleanDigits;

    final parsed = int.tryParse(truncated);
    if (parsed == null) {
      return oldValue;
    }

    final formatted = CurrencyFormatter.format(parsed, includeSymbol: false);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Extension on [double] for percentages.
extension PercentX on double {
  /// Formats the value with one decimal and a comma, e.g. "45,5%".
  String toPercent() => '${toStringAsFixed(1).replaceFirst('.', ',')}%';
}

/// Extension on [int] for IDR formatting.
extension CurrencyIntX on int {
  /// Formats the integer as IDR with standard "Rp " prefix.
  String toIdr({bool includeSymbol = true}) {
    return CurrencyFormatter.format(this, includeSymbol: includeSymbol);
  }

  /// Formats the integer compactly (e.g. "Rp 1,5 jt", "Rp 50 rb").
  String toCompactIdr({bool includeSymbol = true}) {
    return CurrencyFormatter.formatCompact(this, includeSymbol: includeSymbol);
  }
}
