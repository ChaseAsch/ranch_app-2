class TagUtils {
  /// Returns true if [tag] falls within the inclusive range [start] → [end].
  /// Comparison is lexicographical (string-based), which works correctly
  /// for zero-padded numeric tags.
  static bool inRange({
    required String tag,
    required String? start,
    required String? end,
  }) {
    final t = tag.trim();
    if (t.isEmpty) return false;

    final s = start?.trim();
    final e = end?.trim();

    final afterStart = s == null || s.isEmpty || t.compareTo(s) >= 0;
    final beforeEnd = e == null || e.isEmpty || t.compareTo(e) <= 0;

    return afterStart && beforeEnd;
  }
}