/// The only file that knows the variable names (`grep -rn fromEnvironment lib/`).
///
/// Values come from `--dart-define` or `--dart-define-from-file=env/prod.json`
/// and are `const`: decided at build time, one value per build.
abstract final class Env {
  /// The public, read-only catalogue (Open Library).
  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'openlibrary.org',
  );

  /// The CRUD backend for the shelf (MockAPI.io), host only.
  static const shelfHost = String.fromEnvironment(
    'SHELF_HOST',
    defaultValue: 'example.invalid',
  );

  /// Path of the shelf resource on that host.
  static const shelfPath = String.fromEnvironment(
    'SHELF_PATH',
    defaultValue: '/api/v1/shelf',
  );

  /// true → the whole app runs on Fake… repositories, no network at all.
  static const useFakes = bool.fromEnvironment('USE_FAKES');

  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
