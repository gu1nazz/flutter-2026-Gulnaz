abstract final class Env {
  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'openlibrary.org',
  );

  static const shelfHost = String.fromEnvironment(
    'SHELF_HOST',
    defaultValue: 'example.invalid',
  );

  static const shelfPath = String.fromEnvironment(
    'SHELF_PATH',
    defaultValue: '/api/v1/shelf',
  );

  static const useFakes = bool.fromEnvironment('USE_FAKES');

  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
