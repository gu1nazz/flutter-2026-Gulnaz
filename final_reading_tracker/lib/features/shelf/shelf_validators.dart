abstract final class ShelfValidators {
  static String? notEmpty(String? v) =>
      (v ?? '').trim().isEmpty ? 'Required' : null;

  static String? totalPages(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null;
    final n = int.tryParse(t);
    if (n == null || n <= 0) return 'A positive number';
    return null;
  }

  static String? pagesRead(String? v, String totalText) {
    final read = int.tryParse((v ?? '').trim());
    if (read == null) return 'Required';
    final total = int.tryParse(totalText.trim());
    if (total != null && read > total) return 'More than the total ($total)';
    return null;
  }
}
