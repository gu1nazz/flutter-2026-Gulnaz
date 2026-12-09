class AuthorRef {
  const AuthorRef({required this.key});

  factory AuthorRef.fromJson(Map<String, dynamic> json) => switch (json) {
    {'author': {'key': final String key}} => AuthorRef(key: key),
    _ => throw TypeError(),
  };

  final String key;

  Uri get webUrl => Uri.https('openlibrary.org', key);

  Map<String, dynamic> toJson() => {
    'author': {'key': key},
  };
}
