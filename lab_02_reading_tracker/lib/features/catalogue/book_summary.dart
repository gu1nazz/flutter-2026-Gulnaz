/// One row of an Open Library search (`/search.json` → `docs[]`).
/// Immutable: final fields, const constructor, copyWith.
class BookSummary {
  const BookSummary({
    required this.key,
    required this.title,
    required this.authors,
    this.firstPublishYear,
    this.coverId,
    this.editionCount,
  });

  /// The JSON sends numbers as `num`; we convert. Optional fields are `T?`.
  /// A wrong type throws TypeError here, and the repository turns it into
  /// BadResponseException with the field in the message.
  factory BookSummary.fromJson(Map<String, dynamic> json) => BookSummary(
        key: json['key'] as String,
        title: json['title'] as String,
        authors: [
          for (final a in (json['author_name'] as List<dynamic>?) ?? const [])
            a as String,
        ],
        firstPublishYear: (json['first_publish_year'] as num?)?.toInt(),
        coverId: (json['cover_i'] as num?)?.toInt(),
        editionCount: (json['edition_count'] as num?)?.toInt(),
      );

  /// `/works/OL893415W`
  final String key;
  final String title;
  final List<String> authors;
  final int? firstPublishYear;
  final int? coverId;
  final int? editionCount;

  /// Derived values live in the model, never in build().
  String get authorLine => authors.isEmpty ? 'Unknown author' : authors.join(', ');

  /// `https://covers.openlibrary.org/b/id/<id>-M.jpg`, or null without a cover.
  Uri? coverUrl({String size = 'M'}) => switch (coverId) {
        final id? when id > 0 =>
          Uri.https('covers.openlibrary.org', '/b/id/$id-$size.jpg'),
        _ => null,
      };

  Map<String, dynamic> toJson() => {
        'key': key,
        'title': title,
        'author_name': authors,
        'first_publish_year': firstPublishYear,
        'cover_i': coverId,
        'edition_count': editionCount,
      };

  BookSummary copyWith({String? title, List<String>? authors}) => BookSummary(
        key: key,
        title: title ?? this.title,
        authors: authors ?? this.authors,
        firstPublishYear: firstPublishYear,
        coverId: coverId,
        editionCount: editionCount,
      );

  @override
  bool operator ==(Object other) => other is BookSummary && other.key == key;

  @override
  int get hashCode => key.hashCode;
}
