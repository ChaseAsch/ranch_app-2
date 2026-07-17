import 'package:intl/intl.dart';
import 'string_utils.dart';

class Formatters {
  // ------------------------------------------------------------
  // Currency formatter
  // ------------------------------------------------------------
  static final NumberFormat _currency = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  static String currency(String? value) {
    if (StringUtils.isEmpty(value)) return '—';

    final cleaned = value!.trim();
    final num? parsed = num.tryParse(cleaned);

    return parsed == null ? cleaned : _currency.format(parsed);
  }

  // ------------------------------------------------------------
  // Weight formatter
  // ------------------------------------------------------------
  static String weight(String? value, String? unit) {
    if (StringUtils.isEmpty(value)) return '—';

    final cleaned = value!.trim();
    final u = unit?.trim() ?? '';

    return u.isEmpty ? cleaned : '$cleaned $u';
  }

  // ------------------------------------------------------------
  // Date passthrough (kept for compatibility)
  // ------------------------------------------------------------
  static String date(String? value) {
    if (StringUtils.isEmpty(value)) return '—';
    return value!.trim();
  }

  // ------------------------------------------------------------
  // Dash fallback
  // ------------------------------------------------------------
  static String orDash(String? value) {
    return StringUtils.orDash(value);
  }

  // ------------------------------------------------------------
  // DateTime → String
  // ------------------------------------------------------------
  static String dateFromDateTime(DateTime date) {
    return DateFormat('MM/dd/yy').format(date);
  }

  // ------------------------------------------------------------
  // Additional safe formatters (non-breaking)
  // ------------------------------------------------------------
  static String number(num? value) {
    return value == null ? '—' : NumberFormat('#,###').format(value);
  }

  static String compact(num? value) {
    return value == null ? '—' : NumberFormat.compact().format(value);
  }

  static String percent(num? value) {
    return value == null ? '—' : NumberFormat.percentPattern().format(value);
  }
}