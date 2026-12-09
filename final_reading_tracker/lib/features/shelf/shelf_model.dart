import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

class ShelfModel extends ChangeNotifier {
  ShelfModel(this._repo, {this._filter});

  final ShelfRepository _repo;

  List<ShelfEntry> _items = const [];
  ApiException? error;
  bool loading = false;

  bool saving = false;

  ReadingStatus? _filter;

  List<ShelfEntry> get items => _items;

  ReadingStatus? get filter => _filter;

  List<ShelfEntry> get visible {
    final f = _filter;
    return [
      for (final e in _items)
        if (f == null || e.status == f) e,
    ]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  }

  int get count => _items.length;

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

  Future<ShelfEntry?> save(ShelfEntry entry) async {
    if (saving) return null;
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
