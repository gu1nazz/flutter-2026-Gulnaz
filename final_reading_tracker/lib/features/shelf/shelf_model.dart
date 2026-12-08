import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

/// My shelf's state. Takes the repository through the constructor; knows
/// nothing about BuildContext, SnackBar, Navigator or mounted.
class ShelfModel extends ChangeNotifier {
  ShelfModel(this._repo, {this._filter});

  final ShelfRepository _repo;

  List<ShelfEntry> _items = const [];
  ApiException? error;
  bool loading = false;

  /// true while a create/update/delete is in flight: buttons are disabled,
  /// so a double tap sends one request.
  bool saving = false;

  ReadingStatus? _filter;

  /// Everything the server returned, in the server's order.
  List<ShelfEntry> get items => _items;

  ReadingStatus? get filter => _filter;

  /// What the list shows: filtered by status and sorted by title — a new
  /// list every time, the server's list is never mutated in place.
  List<ShelfEntry> get visible {
    final f = _filter;
    return [
      for (final e in _items)
        if (f == null || e.status == f) e,
    ]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  }

  /// For the badge on the navigation bar (watched with select).
  int get count => _items.length;

  /// The join with the catalogue: is this Open Library work on my shelf?
  bool hasBook(String bookKey) => _items.any((e) => e.bookKey == bookKey);

  int get readingCount =>
      _items.where((e) => e.status == ReadingStatus.reading).length;

  void setFilter(ReadingStatus? f) {
    _filter = f;
    notifyListeners();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      _items = await _repo.getAll();
    } on ApiException catch (e) {
      error = e;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Create or update. Returns what the SERVER saved; the list shows the
  /// server's answer, not a local guess. Throws ApiException to the form.
  Future<ShelfEntry?> save(ShelfEntry entry) async {
    if (saving) return null; // a second tap while in flight: ignored
    saving = true;
    notifyListeners();
    try {
      if (entry.isNew) {
        final saved = await _repo.create(entry);
        _items = [..._items, saved];
        return saved;
      }
      final saved = await _repo.update(entry);
      _items = [for (final e in _items) e.id == saved.id ? saved : e];
      return saved;
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  /// Removed from the list only after the server said yes.
  Future<void> delete(String id) async {
    saving = true;
    notifyListeners();
    try {
      await _repo.delete(id);
      _items = [
        for (final e in _items)
          if (e.id != id) e,
      ];
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
