/// The form's rules as plain functions — a unit test calls them directly.
abstract final class ShelfValidators {
  static String? notEmpty(String? v) =>
      (v ?? '').trim().isEmpty ? 'Required' : null;

  /// Optional, but if given: a positive whole number.
  static String? totalPages(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null;
    final n = int.tryParse(t);
    if (n == null || n <= 0) return 'A positive number';
    return null;
  }

  /// Depends on another field: pages read cannot exceed the total.
  static String? pagesRead(String? v, String totalText) {
    final read = int.tryParse((v ?? '').trim());
    if (read == null) return 'Required';
    final total = int.tryParse(totalText.trim());
    if (total != null && read > total) return 'More than the total ($total)';
    return null;
  }
}
