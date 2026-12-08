import '../../core/api/api_exception.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

/// An in-memory shelf: deterministic ids, can fail on demand.
/// Used by the tests and by `--dart-define=USE_FAKES=true`.
class FakeShelfRepository implements ShelfRepository {
  FakeShelfRepository({
    this.fail = false,
    this.failure = const NoConnectionException(),
    this.delay = Duration.zero,
    List<ShelfEntry>? seed,
  }) : _items = [...(seed ?? _seed)];

  /// true → every call throws [failure].
  bool fail;

  /// What a failing call throws: NoConnection by default, or e.g.
  /// ServerException(503) for a widget test.
  ApiException failure;
  Duration delay;

  final List<ShelfEntry> _items;
  int _nextId = 100;

  static final _seed = [
    ShelfEntry(
      id: '1',
      bookKey: '/works/OL893415W',
      title: 'Dune',
      author: 'Frank Herbert',
      status: ReadingStatus.reading,
      pagesRead: 210,
      totalPages: 600,
      coverId: 11481354,
      startedAt: DateTime(2026, 11, 20),
    ),
    const ShelfEntry(
      id: '2',
      bookKey: '/works/OL27448W',
      title: 'The Lord of the Rings',
      author: 'J.R.R. Tolkien',
      status: ReadingStatus.wantToRead,
      pagesRead: 0,
      totalPages: 1178,
      coverId: 14625765,
    ),
    const ShelfEntry(
      id: '3',
      bookKey: '/works/OL1168083W',
      title: 'Nineteen Eighty-Four',
      author: 'George Orwell',
      status: ReadingStatus.finished,
      pagesRead: 328,
      totalPages: 328,
      rating: 5,
      review: 'Still true.',
    ),
  ];

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw failure;
  }

  @override
  Future<List<ShelfEntry>> getAll() async {
    await _wait();
    return List.unmodifiable(_items);
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    await _wait();
    return _items.where((e) => e.id == id).firstOrNull ??
        (throw const NotFoundException());
  }

  @override
  Future<ShelfEntry> create(ShelfEntry draft) async {
    await _wait();
    final saved = draft.copyWith(id: '${_nextId++}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    await _wait();
    final i = _items.indexWhere((e) => e.id == entry.id);
    if (i < 0) throw const NotFoundException();
    _items[i] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    final before = _items.length;
    _items.removeWhere((e) => e.id == id);
    if (_items.length == before) throw const NotFoundException();
  }
}
