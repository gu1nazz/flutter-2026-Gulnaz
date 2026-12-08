import '../shelf/reading_status.dart';
import '../shelf/shelf_entry.dart';

/// The numbers on the statistics screen, computed from my shelf.
/// A plain class with no Flutter import, so a unit test builds it from a list.
class ReadingStats {
  const ReadingStats({
    required this.total,
    required this.byStatus,
    required this.pagesRead,
    this.averageProgress,
  });

  factory ReadingStats.from(List<ShelfEntry> entries) {
    final byStatus = {for (final s in ReadingStatus.values) s: 0};
    var pages = 0;
    final progresses = <double>[];
    for (final e in entries) {
      byStatus.update(e.status, (n) => n + 1);
      pages += e.pagesRead;
      if (e.progress case final p?) progresses.add(p);
    }
    return ReadingStats(
      total: entries.length,
      byStatus: Map.unmodifiable(byStatus),
      pagesRead: pages,
      averageProgress: progresses.isEmpty
          ? null
          : progresses.reduce((a, b) => a + b) / progresses.length,
    );
  }

  final int total;
  final Map<ReadingStatus, int> byStatus;

  /// Pages read across every book on the shelf.
  final int pagesRead;

  /// 0..1: the mean progress of the books that know their page count;
  /// null when no book has a page count.
  final double? averageProgress;

  int count(ReadingStatus status) => byStatus[status] ?? 0;

  /// "42 %" or "–" when there is nothing to average.
  String get averageLabel => switch (averageProgress) {
    final p? => '${(p * 100).round()} %',
    null => '–',
  };
}
