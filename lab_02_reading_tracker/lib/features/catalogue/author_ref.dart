/// `{"author": {"key": "/authors/OL79034A"}, "type": {"key": "/type/author_role"}}`
/// — two levels of nesting, read with pattern matching instead of `!`.
class AuthorRef {
  const AuthorRef({required this.key});

  factory AuthorRef.fromJson(Map<String, dynamic> json) => switch (json) {
        {'author': {'key': final String key}} => AuthorRef(key: key),
        _ => throw TypeError(),
      };

  /// `/authors/OL79034A`
  final String key;

  Uri get webUrl => Uri.https('openlibrary.org', key);

  Map<String, dynamic> toJson() => {
        'author': {'key': key},
      };
}
