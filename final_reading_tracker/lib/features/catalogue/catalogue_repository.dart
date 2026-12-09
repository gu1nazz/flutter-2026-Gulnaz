import 'book_summary.dart';
import 'work.dart';

typedef CatalogueResult = ({List<BookSummary> items, bool fromCache});

abstract interface class CatalogueRepository {
  Future<CatalogueResult> search(String query);

  Future<Work> getWork(String key);
}
