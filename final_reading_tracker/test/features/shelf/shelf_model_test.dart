import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

void main() {
  group('ShelfModel', () {
    test('load → items from the repository', () async {
      final m = ShelfModel(FakeShelfRepository());

      await m.load();

      expect(m.items, hasLength(3));
      expect(m.count, 3);
      expect(m.loading, isFalse);
    });

    test('load → NoConnection sets error', () async {
      final m = ShelfModel(FakeShelfRepository(fail: true));

      await m.load();

      expect(m.error, isA<NoConnectionException>());
      expect(m.loading, isFalse);
    });

    test(
      'filter + sort: a new list, the server order is not mutated',
      () async {
        final m = ShelfModel(FakeShelfRepository());
        await m.load();
        final serverOrder = [for (final e in m.items) e.id];

        m.setFilter(ReadingStatus.finished);

        expect(m.visible.single.title, 'Nineteen Eighty-Four');
        expect([for (final e in m.items) e.id], serverOrder);
      },
    );

    test('save a draft → the server id is in the list', () async {
      final m = ShelfModel(FakeShelfRepository());
      await m.load();

      final saved = await m.save(
        const ShelfEntry.draft(title: 'Emma', author: 'Jane Austen'),
      );

      expect(saved?.id, isNotEmpty);
      expect(m.items.map((e) => e.title), contains('Emma'));
      expect(m.saving, isFalse);
    });

    test('delete → gone only after the server said yes', () async {
      final repo = FakeShelfRepository();
      final m = ShelfModel(repo);
      await m.load();

      repo.fail = true;
      await expectLater(m.delete('1'), throwsA(isA<NoConnectionException>()));
      expect(m.count, 3); // server said no → still there

      repo.fail = false;
      await m.delete('1');
      expect(m.count, 2);
    });
  });
}
