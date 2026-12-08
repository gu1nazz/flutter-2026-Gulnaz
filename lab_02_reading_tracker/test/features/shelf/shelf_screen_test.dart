import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/shelf/shelf_screen.dart';

void main() {
  testWidgets('ServerException(503): status in the text, Retry reloads', (
    tester,
  ) async {
    // No coverId: no network images inside a widget test.
    final repo = FakeShelfRepository(
      fail: true,
      failure: const ServerException(503),
      seed: const [
        ShelfEntry(
          id: '1',
          bookKey: '/works/OL893415W',
          title: 'Dune',
          author: 'Frank Herbert',
          status: ReadingStatus.reading,
          pagesRead: 10,
        ),
      ],
    );
    final model = ShelfModel(repo);
    await model.load();

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: model,
          child: ShelfScreen(onFindBooks: () {}),
        ),
      ),
    );

    expect(find.text('Server error 503'), findsOneWidget);

    repo
      ..fail = false
      ..delay = const Duration(seconds: 1);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Dune'), findsOneWidget);
  });
}
