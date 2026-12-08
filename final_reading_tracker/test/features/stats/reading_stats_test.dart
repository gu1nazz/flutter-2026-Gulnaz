import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/stats/reading_stats.dart';

const _reading = ShelfEntry(
  id: '1',
  bookKey: '/works/A',
  title: 'A',
  author: 'X',
  status: ReadingStatus.reading,
  pagesRead: 150,
  totalPages: 600,
);

const _finished = ShelfEntry(
  id: '2',
  bookKey: '/works/B',
  title: 'B',
  author: 'Y',
  status: ReadingStatus.finished,
  pagesRead: 328,
  totalPages: 328,
);

const _noTotal = ShelfEntry(
  id: '3',
  bookKey: '/works/C',
  title: 'C',
  author: 'Z',
  status: ReadingStatus.wantToRead,
  pagesRead: 0,
);

void main() {
  group('ReadingStats', () {
    test('an empty shelf: zeros and no average', () {
      final s = ReadingStats.from(const []);
      expect(s.total, 0);
      for (final status in ReadingStatus.values) {
        expect(s.count(status), 0);
      }
      expect(s.pagesRead, 0);
      expect(s.averageProgress, isNull);
      expect(s.averageLabel, '–');
    });

    test('counts per status and pages read are summed', () {
      final s = ReadingStats.from(const [_reading, _finished, _noTotal]);
      expect(s.total, 3);
      expect(s.count(ReadingStatus.reading), 1);
      expect(s.count(ReadingStatus.finished), 1);
      expect(s.count(ReadingStatus.wantToRead), 1);
      expect(s.pagesRead, 478);
    });

    test('a book without a page count is left out of the average', () {
      // (150/600 + 328/328) / 2 = (0.25 + 1) / 2 = 0.625
      final s = ReadingStats.from(const [_reading, _finished, _noTotal]);
      expect(s.averageProgress, 0.625);
      expect(s.averageLabel, '63 %');
    });
  });
}
