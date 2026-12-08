import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'book_summary.dart';
import 'catalogue_repository.dart';

/// The catalogue's state: query, items, loading, error, fromCache.
/// No BuildContext, no SnackBar, no Navigator — a plain object a test can drive.
class CatalogueModel extends ChangeNotifier {
  CatalogueModel(
    this._repo, {
    this.initialQuery = 'tolkien',
    this.debounce = const Duration(milliseconds: 400),
  }) : query = initialQuery;

  final CatalogueRepository _repo;
  final String initialQuery;
  final Duration debounce;

  String query;
  List<BookSummary> items = const [];
  ApiException? error;
  bool loading = false;
  bool fromCache = false;

  Timer? _debounce;

  /// Every load gets a number; an answer that is not the newest is ignored,
  /// so a slow old search never overwrites a newer one.
  int _generation = 0;

  bool get isEmpty => !loading && error == null && items.isEmpty;

  /// Called on every keystroke: the request goes out 400 ms after the last one.
  void onQueryChanged(String q) {
    query = q;
    _debounce?.cancel();
    _debounce = Timer(debounce, load);
  }

  Future<void> load() async {
    _debounce?.cancel();
    final q = query.trim();
    final gen = ++_generation;
    if (q.isEmpty) {
      items = const [];
      error = null;
      loading = false;
      fromCache = false;
      notifyListeners();
      return;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.search(q);
      if (gen != _generation) return;
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (e) {
      if (gen != _generation) return;
      error = e;
    } finally {
      if (gen == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }

  /// Empty state action: back to the starting search.
  Future<void> reset() {
    query = initialQuery;
    return load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
