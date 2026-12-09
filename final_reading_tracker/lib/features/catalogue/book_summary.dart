class BookSummary {
  const BookSummary({
    required this.key,
    required this.title,
    required this.authors,
    this.firstPublishYear,
    this.coverId,
    this.editionCount,
  });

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

  final String key;
  final String title;
  final List<String> authors;
  final int? firstPublishYear;
  final int? coverId;
  final int? editionCount;

  String get authorLine =>
      authors.isEmpty ? 'Unknown author' : authors.join(', ');

  Uri? coverUrl({String size = 'M'}) => switch (coverId) {
    final id? when id > 0 => Uri.https(
      'covers.openlibrary.org',
      '/b/id/$id-$size.jpg',
    ),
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
