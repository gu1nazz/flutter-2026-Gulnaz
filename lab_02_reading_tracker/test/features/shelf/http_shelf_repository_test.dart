import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/http_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

import '../../fakes/fake_secure_store.dart';

HttpShelfRepository _repo(MockClientHandler handler, {String? token}) =>
    HttpShelfRepository(
      ApiClient(
        MockClient(handler),
        host: 'example.mockapi.io',
        store: FakeSecureStore(token),
      ),
      path: '/api/v1/shelf',
    );

const _draft = ShelfEntry.draft(
  bookKey: '/works/OL893415W',
  title: 'Dune',
  author: 'Frank Herbert',
);

void main() {
  group('HttpShelfRepository', () {
    test(
      'create: POST, JSON body, Bearer token, 201 → the saved entry',
      () async {
        late http.Request sent;
        final repo = _repo((req) async {
          sent = req;
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          return http.Response(jsonEncode({...body, 'id': '42'}), 201);
        }, token: 'tok_1');

        final saved = await repo.create(_draft);

        expect(sent.method, 'POST');
        expect(sent.url.path, '/api/v1/shelf');
        expect(sent.headers['Content-Type'], startsWith('application/json'));
        expect(sent.headers['Authorization'], 'Bearer tok_1');
        expect(saved.id, '42');
      },
    );

    test(
      'create answered with 200 instead of 201 → BadResponseException',
      () async {
        final repo = _repo((_) async => http.Response('{}', 200));

        await expectLater(
          repo.create(_draft),
          throwsA(isA<BadResponseException>()),
        );
      },
    );

    test('delete of a missing id: 404 → NotFoundException', () async {
      final repo = _repo((_) async => http.Response('"Not found"', 404));

      await expectLater(repo.delete('99'), throwsA(isA<NotFoundException>()));
    });

    test('401 → UnauthorizedException (the app goes back to login)', () async {
      final repo = _repo((_) async => http.Response('', 401));

      await expectLater(repo.getAll(), throwsA(isA<UnauthorizedException>()));
    });
  });
}
