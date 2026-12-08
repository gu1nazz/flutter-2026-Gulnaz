import '../../core/api/api_exception.dart';
import 'author_ref.dart';
import 'book_summary.dart';
import 'catalogue_repository.dart';
import 'work.dart';
import 'work_link.dart';

/// Deterministic, offline, and able to fail on demand.
/// Used by the tests and by `--dart-define=USE_FAKES=true`.
class FakeCatalogueRepository implements CatalogueRepository {
  FakeCatalogueRepository({
    this.fail = false,
    this.failure = const NoConnectionException(),
    this.delay = Duration.zero,
  });

  /// true → every call throws [failure].
  bool fail;

  /// What a failing call throws: NoConnection by default, or e.g.
  /// ServerException(503) for a widget test.
  ApiException failure;
  Duration delay;

  static const books = [
    BookSummary(
      key: '/works/OL893415W',
      title: 'Dune',
      authors: ['Frank Herbert'],
      firstPublishYear: 1965,
      coverId: 11481354,
      editionCount: 120,
    ),
    BookSummary(
      key: '/works/OL27448W',
      title: 'The Lord of the Rings',
      authors: ['J.R.R. Tolkien'],
      firstPublishYear: 1954,
      coverId: 14625765,
      editionCount: 250,
    ),
    BookSummary(
      key: '/works/OL1168083W',
      title: 'Nineteen Eighty-Four',
      authors: ['George Orwell'],
      firstPublishYear: 1949,
      editionCount: 300,
    ),
  ];

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw failure;
  }

  @override
  Future<CatalogueResult> search(String query) async {
    await _wait();
    final q = query.toLowerCase();
    return (
      items: [
        for (final b in books)
          if (b.title.toLowerCase().contains(q) ||
              b.authorLine.toLowerCase().contains(q))
            b,
      ],
      fromCache: false,
    );
  }

  @override
  Future<Work> getWork(String key) async {
    await _wait();
    final book = books.where((b) => b.key == key).firstOrNull;
    if (book == null) throw const NotFoundException();
    return Work(
      key: book.key,
      title: book.title,
      description: 'A fake description of ${book.title}, for the demo mode.',
      subjects: const ['Fiction', 'Classics'],
      covers: [if (book.coverId case final id?) id],
      links: const [
        WorkLink(title: 'Open Library', url: 'https://openlibrary.org'),
      ],
      authors: const [AuthorRef(key: '/authors/OL1A')],
    );
  }
}
