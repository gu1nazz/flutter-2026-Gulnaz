import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'book_summary.dart';

/// The last good search, in Documents (survives restarts; Temporary does not).
/// The directory is injectable so tests can use a temp folder.
class CatalogueCache {
  CatalogueCache([Future<Directory> Function()? directory])
    : _directory = directory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directory;

  static const _fileName = 'catalogue.json';

  Future<File> _file() async => File('${(await _directory()).path}/$_fileName');

  Future<void> save(String query, List<BookSummary> items) async {
    final file = await _file();
    await file.writeAsString(
      jsonEncode({
        'savedAt': DateTime.now().toIso8601String(),
        'query': query,
        'items': [for (final b in items) b.toJson()],
      }),
    );
  }

  /// null when nothing was saved yet, or the file cannot be read.
  Future<List<BookSummary>?> load() async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      final data =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      return [
        for (final item in data['items'] as List<dynamic>)
          BookSummary.fromJson(item as Map<String, dynamic>),
      ];
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
