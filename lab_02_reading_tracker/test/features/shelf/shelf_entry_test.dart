import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

// What MockAPI returns for one shelf entry.
Map<String, dynamic> _json() => {
      'id': '7',
      'createdAt': '2026-12-08T10:00:00.000Z',
      'bookKey': '/works/OL893415W',
      'title': 'Dune',
      'author': 'Frank Herbert',
      'coverId': 11481354,
      'status': 'reading',
      'pagesRead': 150,
      'totalPages': 600,
      'rating': null,
      'review': null,
      'startedAt': '2026-11-20T00:00:00.000',
    };

void main() {
  group('ShelfEntry', () {
    test('a valid entry parses, nulls stay null', () {
      final e = ShelfEntry.fromJson(_json());

      expect(e.status, ReadingStatus.reading);
      expect(e.rating, isNull);
      expect(e.startedAt, DateTime(2026, 11, 20));
    });

    test('toJson → fromJson round-trips', () {
      final e = ShelfEntry.fromJson(_json());

      expect(ShelfEntry.fromJson(e.toJson()).toJson(), e.toJson());
    });

    test('pagesRead as a String throws a TypeError', () {
      final json = _json()..['pagesRead'] = '150';

      expect(() => ShelfEntry.fromJson(json), throwsA(isA<TypeError>()));
    });

    test('progress is derived in the model: 150 / 600 = 0.25', () {
      expect(ShelfEntry.fromJson(_json()).progress, 0.25);
    });

    test('progress is null when the total is unknown', () {
      final json = _json()..['totalPages'] = null;

      expect(ShelfEntry.fromJson(json).progress, isNull);
    });

    test('create JSON has no id — the server assigns it', () {
      const draft = ShelfEntry.draft(title: 'Dune', author: 'F. H.');

      expect(draft.toCreateJson().containsKey('id'), isFalse);
    });
  });
}
