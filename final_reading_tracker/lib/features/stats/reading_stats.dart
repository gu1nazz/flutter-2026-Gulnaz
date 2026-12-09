import '../shelf/reading_status.dart';
import '../shelf/shelf_entry.dart';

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

  final int pagesRead;

  final double? averageProgress;

  int count(ReadingStatus status) => byStatus[status] ?? 0;

  String get averageLabel => switch (averageProgress) {
    final p? => '${(p * 100).round()} %',
    null => '–',
  };
}
