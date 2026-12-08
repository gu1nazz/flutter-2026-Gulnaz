import 'book_summary.dart';
import 'work.dart';

/// [fromCache] is true when the network failed and the last good list was
/// returned from the file instead.
typedef CatalogueResult = ({List<BookSummary> items, bool fromCache});

/// The contract the model depends on. Two implementations: Http… (Open
/// Library) and Fake… (tests and USE_FAKES).
abstract interface class CatalogueRepository {
  /// Search through the API's own query — never fetch everything and filter.
  Future<CatalogueResult> search(String query);

  /// One work by its key, e.g. `/works/OL893415W`.
  Future<Work> getWork(String key);
}
