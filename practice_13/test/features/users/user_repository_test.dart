import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/http_user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

import '../../fakes/fake_secure_store.dart';

/// A real HttpUserRepository on a fake network: MockClient answers instead
/// of the server. This is why ApiClient takes an http.Client in its
/// constructor.
HttpUserRepository _repo(MockClientHandler handler) => HttpUserRepository(
      ApiClient(MockClient(handler), FakeSecureStore()),
      UsersCache(), // never touched: these calls fail before the cache
    );

void main() {
  group('HttpUserRepository: status → exception', () {
    test('404 → NotFoundException', () async {
      final repo = _repo((_) async => http.Response('{"error":"gone"}', 404));

      await expectLater(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 → ServerException', () async {
      final repo = _repo((_) async => http.Response('oops', 500));

      await expectLater(repo.getById(1), throwsA(isA<ServerException>()));
    });

    test('SocketException → NoConnectionException', () async {
      final repo = _repo((_) async => throw const SocketException('down'));

      await expectLater(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });
  });

  group('HttpUserRepository: the planted lat bug (Level 5)', () {
    test('"lat" as a number → BadResponseException, not a crash', () async {
      const body = '[{"id":1,"name":"Leanne Graham","username":"Bret",'
          '"email":"Sincere@april.biz","address":{"street":"Kulas Light",'
          '"suite":"Apt. 556","city":"Gwenborough","zipcode":"92998-3874",'
          '"geo":{"lat":-37.3159,"lng":"81.1496"}},'
          '"phone":"1-770-736-8031","website":"hildegard.org",'
          '"company":{"name":"Romaguera-Crona","catchPhrase":"x","bs":"y"}}]';
      final repo = _repo((_) async => http.Response(body, 200));

      await expectLater(repo.getAll(), throwsA(isA<BadResponseException>()));
    });
  });
}
