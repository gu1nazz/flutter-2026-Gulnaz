import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/shelf/shelf_validators.dart';

void main() {
  group('ShelfValidators.pagesRead depends on total pages', () {
    test('more pages read than the total → an error under pages read', () {
      expect(
        ShelfValidators.pagesRead('700', '600'),
        'More than the total (600)',
      );
    });

    test('total typed first, then a smaller pages read → valid', () {
      expect(ShelfValidators.pagesRead('150', '600'), isNull);
    });

    test('total unknown → any pages read is valid', () {
      expect(ShelfValidators.pagesRead('150', ''), isNull);
    });

    test('total must be positive', () {
      expect(ShelfValidators.totalPages('0'), isNotNull);
      expect(ShelfValidators.totalPages(''), isNull);
    });
  });
}
