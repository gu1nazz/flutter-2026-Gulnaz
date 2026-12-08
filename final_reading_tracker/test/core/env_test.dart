import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/env.dart';

void main() {
  // `flutter test` passes no --dart-define: these are the defaults.
  test('defaults without --dart-define', () {
    expect(Env.name, 'local');
    expect(Env.catalogueHost, 'openlibrary.org');
    expect(Env.shelfPath, '/api/v1/shelf');
    expect(Env.useFakes, isFalse);
  });
}
