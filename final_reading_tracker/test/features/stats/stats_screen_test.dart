import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/stats/stats_screen.dart';

// No coverId: no network images inside a widget test.
const _seed = [
  ShelfEntry(
    id: '1',
    bookKey: '/works/A',
    title: 'A',
    author: 'X',
    status: ReadingStatus.reading,
    pagesRead: 150,
    totalPages: 600,
  ),
  ShelfEntry(
    id: '2',
    bookKey: '/works/B',
    title: 'B',
    author: 'Y',
    status: ReadingStatus.finished,
    pagesRead: 328,
    totalPages: 328,
  ),
];

Future<void> _pump(WidgetTester tester, ShelfModel model) => tester.pumpWidget(
  MaterialApp(
    home: ChangeNotifierProvider.value(
      value: model,
      child: const StatsScreen(),
    ),
  ),
);

/// The top of the card that holds [text]: cards in one row share it.
double _top(WidgetTester tester, String text) => tester
    .getTopLeft(find.ancestor(of: find.text(text), matching: find.byType(Card)))
    .dy;

void main() {
  testWidgets('numbers from the shelf; one column on a phone, three from 600', (
    tester,
  ) async {
    final model = ShelfModel(FakeShelfRepository(seed: _seed));
    await model.load();
    addTearDown(tester.view.reset);

    // A phone: 400 px wide → one card per row.
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 900);
    await _pump(tester, model);

    expect(find.text('Books on the shelf'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('478'), findsOneWidget);
    expect(find.text('63 %'), findsOneWidget);
    expect(
      _top(tester, 'Books on the shelf'),
      lessThan(_top(tester, 'Want to read')),
    );

    // A tablet: 900 px wide → the first two cards share a row.
    tester.view.physicalSize = const Size(900, 900);
    await tester.pumpAndSettle();
    expect(_top(tester, 'Books on the shelf'), _top(tester, 'Want to read'));
  });

  testWidgets('an empty shelf → an empty state, not a grid of zeros', (
    tester,
  ) async {
    final model = ShelfModel(FakeShelfRepository(seed: const []));
    await model.load();
    await _pump(tester, model);

    expect(find.text('No statistics yet'), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
  });
}
