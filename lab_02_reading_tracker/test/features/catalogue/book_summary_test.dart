import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/catalogue/book_summary.dart';

// One doc from https://openlibrary.org/search.json?q=dune (fields trimmed).
Map<String, dynamic> _doc() => {
      'key': '/works/OL893415W',
      'title': 'Dune',
      'author_name': ['Frank Herbert'],
      'first_publish_year': 1965,
      'cover_i': 11481354,
      'edition_count': 120,
    };

void main() {
  group('BookSummary.fromJson', () {
    test('a valid doc parses', () {
      final b = BookSummary.fromJson(_doc());

      expect(b.title, 'Dune');
      expect(b.authorLine, 'Frank Herbert');
      expect(b.firstPublishYear, 1965);
      expect(b.coverUrl().toString(),
          'https://covers.openlibrary.org/b/id/11481354-M.jpg');
    });

    test('missing optional fields are null, not a crash', () {
      final b = BookSummary.fromJson({'key': '/works/X', 'title': 'X'});

      expect(b.authors, isEmpty);
      expect(b.authorLine, 'Unknown author');
      expect(b.coverUrl(), isNull);
    });

    test('a number where a String is expected throws a TypeError', () {
      final json = _doc()..['title'] = 42;

      expect(() => BookSummary.fromJson(json), throwsA(isA<TypeError>()));
    });

    test('toJson → fromJson round-trips', () {
      final b = BookSummary.fromJson(_doc());

      expect(BookSummary.fromJson(b.toJson()).toJson(), b.toJson());
    });
  });
}
