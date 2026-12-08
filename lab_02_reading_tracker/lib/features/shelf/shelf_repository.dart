import 'shelf_entry.dart';

/// The contract for my shelf (full CRUD). Http… talks to MockAPI;
/// Fake… keeps a list in memory and can fail on demand.
abstract interface class ShelfRepository {
  Future<List<ShelfEntry>> getAll();
  Future<ShelfEntry> getById(String id);

  /// Returns the entry the server saved (with its new id).
  Future<ShelfEntry> create(ShelfEntry draft);
  Future<ShelfEntry> update(ShelfEntry entry);
  Future<void> delete(String id);
}
