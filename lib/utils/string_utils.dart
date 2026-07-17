import 'package:characters/characters.dart';

class StringUtils {
  /// Returns true if the string is null, empty, or only whitespace.
  static bool isEmpty(String? s) => s == null || s.trim().isEmpty;

  /// Returns true if the string contains non-whitespace characters.
  static bool isNotEmpty(String? s) => !isEmpty(s);

  /// Returns the string trimmed, or '—' if null/empty.
  static String orDash(String? s) => isEmpty(s) ? '—' : s!.trim();

  /// Returns null if the string is empty/whitespace.
  static String? nullIfEmpty(String? s) =>
      isEmpty(s) ? null : s!.trim();

  /// Returns the string trimmed, or '' if null.
  static String safe(String? s) => s?.trim() ?? '';

  /// Capitalizes the first letter safely.
  /// - Trims whitespace
  /// - Leaves the rest unchanged
  /// - Handles Unicode
  static String capitalize(String s) {
    final trimmed = s.trim();
    if (trimmed.isEmpty) return trimmed;

    final first = trimmed.characters.first.toUpperCase();
    final rest = trimmed.characters.skip(1).string;

    return '$first$rest';
  }
}