import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/core/env.dart';

void main() {
  // `flutter test` passes no --dart-define, so these are the defaults:
  // a plain `flutter run` talks to the public host, with no fakes.
  test('defaults without --dart-define', () {
    expect(Env.name, 'local');
    expect(Env.host, 'jsonplaceholder.typicode.com');
    expect(Env.useFakes, isFalse);
  });
}
