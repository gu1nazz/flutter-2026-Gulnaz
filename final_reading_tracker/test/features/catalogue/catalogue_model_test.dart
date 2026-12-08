import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/catalogue/catalogue_model.dart';
import 'package:reading_tracker/features/catalogue/fake_catalogue_repository.dart';

void main() {
  group('CatalogueModel', () {
    test('load → items that match the query', () async {
      final m = CatalogueModel(FakeCatalogueRepository(), initialQuery: 'dune');

      await m.load();

      expect(m.items.single.title, 'Dune');
      expect(m.loading, isFalse);
      expect(m.error, isNull);
    });

    test('load → NoConnection sets error', () async {
      final m = CatalogueModel(FakeCatalogueRepository(fail: true));

      await m.load();

      expect(m.error, isA<NoConnectionException>());
      expect(m.loading, isFalse);
    });

    test('an empty query sends nothing and shows the empty state', () async {
      final repo = FakeCatalogueRepository(fail: true); // would throw if called
      final m = CatalogueModel(repo, initialQuery: '   ');

      await m.load();

      expect(m.error, isNull);
      expect(m.isEmpty, isTrue);
    });
  });
}
