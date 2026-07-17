import 'string_utils.dart';

class ValidationUtils {
  /// Required field validator.
  static String? requiredField(String? value, {String label = 'Field'}) {
    if (StringUtils.isEmpty(value)) {
      return '$label is required';
    }
    return null;
  }

  /// Validates that the value is numeric (int or double).
  /// Returns null if empty (optional field).
  static String? number(String? value, {String label = 'Number'}) {
    if (StringUtils.isEmpty(value)) return null;

    final cleaned = value!.trim();
    return double.tryParse(cleaned) == null
        ? '$label must be numeric'
        : null;
  }

  /// Integer-only validator.
  static String? integer(String? value, {String label = 'Number'}) {
    if (StringUtils.isEmpty(value)) return null;

    final cleaned = value!.trim();
    return int.tryParse(cleaned) == null
        ? '$label must be an integer'
        : null;
  }

  /// Double-only validator.
  static String? decimal(String? value, {String label = 'Number'}) {
    if (StringUtils.isEmpty(value)) return null;

    final cleaned = value!.trim();
    return double.tryParse(cleaned) == null
        ? '$label must be a valid decimal number'
        : null;
  }

  /// Minimum numeric value.
  static String? minValue(String? value, num min, {String label = 'Value'}) {
    if (StringUtils.isEmpty(value)) return null;

    final parsed = num.tryParse(value!.trim());
    if (parsed == null) return '$label must be numeric';
    if (parsed < min) return '$label must be at least $min';

    return null;
  }

  /// Maximum numeric value.
  static String? maxValue(String? value, num max, {String label = 'Value'}) {
    if (StringUtils.isEmpty(value)) return null;

    final parsed = num.tryParse(value!.trim());
    if (parsed == null) return '$label must be numeric';
    if (parsed > max) return '$label must be at most $max';

    return null;
  }

  /// Minimum string length.
  static String? minLength(String? value, int min, {String label = 'Field'}) {
    if (StringUtils.isEmpty(value)) return null;

    final cleaned = value!.trim();
    return cleaned.length < min
        ? '$label must be at least $min characters'
        : null;
  }

  /// Maximum string length.
  static String? maxLength(String? value, int max, {String label = 'Field'}) {
    if (StringUtils.isEmpty(value)) return null;

    final cleaned = value!.trim();
    return cleaned.length > max
        ? '$label must be at most $max characters'
        : null;
  }
}