import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/catalogue/work.dart';

Map<String, dynamic> _work(Object? description) => {
      'key': '/works/OL893415W',
      'title': 'Dune',
      'description': description,
      'covers': [11481354, -1],
      'subjects': ['Science fiction', 'Deserts'],
      'links': [
        {
          'title': 'Wikipedia',
          'url': 'https://en.wikipedia.org/wiki/Dune_(novel)',
          'type': {'key': '/type/link'},
        },
      ],
      'authors': [
        {
          'author': {'key': '/authors/OL79034A'},
          'type': {'key': '/type/author_role'},
        },
      ],
    };

void main() {
  group('Work.fromJson', () {
    test('description as a plain String', () {
      expect(Work.fromJson(_work('A desert planet.')).description,
          'A desert planet.');
    });

    test('description as {type, value} — the same field, another shape', () {
      final w = Work.fromJson(
        _work({'type': '/type/text', 'value': 'A desert planet.'}),
      );

      expect(w.description, 'A desert planet.');
    });

    test('nested links and authors are parsed by their own fromJson', () {
      final w = Work.fromJson(_work(null));

      expect(w.links.single.title, 'Wikipedia');
      expect(w.authors.single.key, '/authors/OL79034A');
      expect(w.covers, [11481354]); // -1 means "no cover"
      expect(w.description, isNull);
    });
  });
}
