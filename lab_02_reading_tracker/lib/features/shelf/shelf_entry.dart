import 'reading_status.dart';

/// One book on my shelf — the collection, stored on MockAPI (full CRUD).
/// Immutable: final fields, const constructor, copyWith; toJson/fromJson
/// round-trip.
class ShelfEntry {
  const ShelfEntry({
    required this.id,
    required this.bookKey,
    required this.title,
    required this.author,
    required this.status,
    required this.pagesRead,
    this.coverId,
    this.totalPages,
    this.rating,
    this.review,
    this.startedAt,
  });

  /// A new entry before the server gave it an id.
  const ShelfEntry.draft({
    this.bookKey = '',
    this.title = '',
    this.author = '',
    this.coverId,
  })  : id = '',
        status = ReadingStatus.wantToRead,
        pagesRead = 0,
        totalPages = null,
        rating = null,
        review = null,
        startedAt = null;

  factory ShelfEntry.fromJson(Map<String, dynamic> json) => ShelfEntry(
        id: json['id'] as String,
        bookKey: json['bookKey'] as String,
        title: json['title'] as String,
        author: json['author'] as String,
        status: ReadingStatus.fromName(json['status'] as String),
        pagesRead: (json['pagesRead'] as num).toInt(),
        coverId: (json['coverId'] as num?)?.toInt(),
        totalPages: (json['totalPages'] as num?)?.toInt(),
        rating: (json['rating'] as num?)?.toInt(),
        review: json['review'] as String?,
        startedAt: _date(json['startedAt']),
      );

  /// ISO text (what we send) or Unix seconds (what MockAPI may generate).
  static DateTime? _date(Object? raw) => switch (raw) {
        null => null,
        final String s => DateTime.parse(s),
        final num n => DateTime.fromMillisecondsSinceEpoch(n.toInt() * 1000),
        _ => throw TypeError(),
      };

  final String id;
  final String bookKey;
  final String title;
  final String author;
  final ReadingStatus status;
  final int pagesRead;
  final int? coverId;
  final int? totalPages;
  final int? rating;
  final String? review;
  final DateTime? startedAt;

  bool get isNew => id.isEmpty;

  /// Derived value: 0.0–1.0, or null when the page count is unknown.
  /// Lives here, never in build().
  double? get progress => switch (totalPages) {
        final total? when total > 0 => (pagesRead / total).clamp(0.0, 1.0),
        _ => null,
      };

  Uri? get coverUrl => switch (coverId) {
        final id? when id > 0 =>
          Uri.https('covers.openlibrary.org', '/b/id/$id-S.jpg'),
        _ => null,
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookKey': bookKey,
        'title': title,
        'author': author,
        'status': status.name,
        'pagesRead': pagesRead,
        'coverId': coverId,
        'totalPages': totalPages,
        'rating': rating,
        'review': review,
        'startedAt': startedAt?.toIso8601String(),
      };

  /// For POST: the server assigns the id.
  Map<String, dynamic> toCreateJson() => toJson()..remove('id');

  ShelfEntry copyWith({
    String? id,
    String? title,
    String? author,
    ReadingStatus? status,
    int? pagesRead,
    int? totalPages,
    int? rating,
    String? review,
    DateTime? startedAt,
  }) =>
      ShelfEntry(
        id: id ?? this.id,
        bookKey: bookKey,
        title: title ?? this.title,
        author: author ?? this.author,
        status: status ?? this.status,
        pagesRead: pagesRead ?? this.pagesRead,
        coverId: coverId,
        totalPages: totalPages ?? this.totalPages,
        rating: rating ?? this.rating,
        review: review ?? this.review,
        startedAt: startedAt ?? this.startedAt,
      );

  @override
  bool operator ==(Object other) => other is ShelfEntry && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
