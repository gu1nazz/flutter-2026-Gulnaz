import 'author_ref.dart';
import 'work_link.dart';

/// One work from Open Library (`/works/OL893415W.json`): the detail screen.
/// Nested objects (links, authors) are parsed by their own fromJson.
class Work {
  const Work({
    required this.key,
    required this.title,
    this.description,
    this.subjects = const [],
    this.covers = const [],
    this.links = const [],
    this.authors = const [],
  });

  factory Work.fromJson(Map<String, dynamic> json) => Work(
        key: json['key'] as String,
        title: json['title'] as String,
        description: _description(json['description']),
        subjects: [
          for (final s in (json['subjects'] as List<dynamic>?) ?? const [])
            s as String,
        ],
        // Open Library uses -1 for "no cover".
        covers: [
          for (final c in (json['covers'] as List<dynamic>?) ?? const [])
            (c as num).toInt(),
        ].where((id) => id > 0).toList(),
        links: [
          for (final l in (json['links'] as List<dynamic>?) ?? const [])
            WorkLink.fromJson(l as Map<String, dynamic>),
        ],
        authors: [
          for (final a in (json['authors'] as List<dynamic>?) ?? const [])
            AuthorRef.fromJson(a as Map<String, dynamic>),
        ],
      );

  /// The API sends either a plain String or `{"type": "/type/text",
  /// "value": "…"}` for the same field.
  static String? _description(Object? raw) => switch (raw) {
        final String s => s,
        {'value': final String v} => v,
        _ => null,
      };

  final String key;
  final String title;
  final String? description;
  final List<String> subjects;
  final List<int> covers;
  final List<WorkLink> links;
  final List<AuthorRef> authors;

  /// The page of this work on the website.
  Uri get webUrl => Uri.https('openlibrary.org', key);

  Uri? get coverUrl => covers.isEmpty
      ? null
      : Uri.https('covers.openlibrary.org', '/b/id/${covers.first}-L.jpg');

  Map<String, dynamic> toJson() => {
        'key': key,
        'title': title,
        'description': description,
        'subjects': subjects,
        'covers': covers,
        'links': [for (final l in links) l.toJson()],
        'authors': [for (final a in authors) a.toJson()],
      };
}
