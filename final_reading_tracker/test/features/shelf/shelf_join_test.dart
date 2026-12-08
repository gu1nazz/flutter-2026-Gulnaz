import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/catalogue/book_summary.dart';
import 'package:reading_tracker/features/catalogue/widgets/book_tile.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

void main() {
  group('the join: a catalogue book on my shelf', () {
    test('hasBook is true only for a work that is on the shelf', () async {
      // The default fake shelf has Dune: /works/OL893415W.
      final m = ShelfModel(FakeShelfRepository());
      expect(m.hasBook('/works/OL893415W'), isFalse); // not loaded yet
      await m.load();
      expect(m.hasBook('/works/OL893415W'), isTrue);
      expect(m.hasBook('/works/OL0000000W'), isFalse);
    });

    testWidgets('the catalogue row shows the mark only for a shelf book', (
      tester,
    ) async {
      final m = ShelfModel(FakeShelfRepository());
      await m.load();

      // No coverId: no network images inside a widget test.
      const onShelf = BookSummary(
        key: '/works/OL893415W',
        title: 'Dune',
        authors: ['Frank Herbert'],
      );
      const notOnShelf = BookSummary(
        key: '/works/OL0000000W',
        title: 'Another book',
        authors: ['Someone'],
      );

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: m,
          child: const MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  BookTile(book: onShelf),
                  BookTile(book: notOnShelf),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.bookmark_added), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });
  });
}
