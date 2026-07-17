import 'package:intl/intl.dart';

/// Legacy-safe date utilities.
/// NOTE: This keeps the original behavior to avoid breaking existing screens.
class DateUtilsRL {
  static final DateFormat _isoFormatter = DateFormat('yyyy-MM-dd');

  /// Formats a DateTime as `YYYY-MM-DD`
  static String format(DateTime date) {
    return _isoFormatter.format(date);
  }

  /// Attempts to parse a date string and returns a normalized `YYYY-MM-DD`.
  /// Returns null if parsing fails.
  static String? tryParse(String? input) {
    if (input == null || input.trim().isEmpty) return null;

    try {
      final parsed = DateTime.parse(input.trim());
      return _isoFormatter.format(parsed);
    } catch (_) {
      return null;
    }
  }
}