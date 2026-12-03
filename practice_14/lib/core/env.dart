/// The only file that knows the variable names.
///
/// The values are baked into the build by `--dart-define` or
/// `--dart-define-from-file=env/prod.json`. They are `const`: the compiler
/// throws away the branch that is not taken (for example the fakes in prod).
abstract final class Env {
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'jsonplaceholder.typicode.com',
  );

  static const useFakes = bool.fromEnvironment('USE_FAKES');

  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
