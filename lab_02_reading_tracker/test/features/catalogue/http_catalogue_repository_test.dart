import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/catalogue/catalogue_cache.dart';
import 'package:reading_tracker/features/catalogue/http_catalogue_repository.dart';

/// A real HttpCatalogueRepository on a fake network (MockClient) and a cache
/// in a temp folder — no Open Library, no path_provider.
void main() {
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp('catalogue'));
  tearDown(() => dir.delete(recursive: true));

  HttpCatalogueRepository repo(MockClientHandler handler) =>
      HttpCatalogueRepository(
        ApiClient(MockClient(handler), host: 'openlibrary.org'),
        CatalogueCache(() async => dir),
      );

  final okBody = jsonEncode({
    'numFound': 1,
    'docs': [
      {
        'key': '/works/OL893415W',
        'title': 'Dune',
        'author_name': ['F. H.'],
      },
    ],
  });

  group('HttpCatalogueRepository', () {
    test('search sends the query to the API, not a local filter', () async {
      late Uri sent;
      final r = repo((req) async {
        sent = req.url;
        return http.Response(okBody, 200);
      });

      final result = await r.search('dune');

      expect(sent.path, '/search.json');
      expect(sent.queryParameters['q'], 'dune');
      expect(result.items.single.title, 'Dune');
      expect(result.fromCache, isFalse);
    });

    test('404 on a work → NotFoundException', () async {
      final r = repo((_) async => http.Response('{}', 404));

      await expectLater(
        r.getWork('/works/X'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('500 → ServerException with the status', () async {
      final r = repo((_) async => http.Response('oops', 500));

      await expectLater(
        r.search('dune'),
        throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
      );
    });

    test('no network and no cache → NoConnectionException', () async {
      final r = repo((_) async => throw const SocketException('down'));

      await expectLater(
        r.search('dune'),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test(
      'no network after a good search → the cached list, fromCache',
      () async {
        var online = true;
        final r = repo((_) async {
          if (!online) throw const SocketException('down');
          return http.Response(okBody, 200);
        });
        await r.search('dune');
        online = false;

        final result = await r.search('dune');

        expect(result.fromCache, isTrue);
        expect(result.items.single.title, 'Dune');
      },
    );

    test(
      'a wrong type in the JSON → BadResponseException, not a crash',
      () async {
        final bad = jsonEncode({
          'docs': [
            {'key': '/works/X', 'title': 42},
          ],
        });
        final r = repo((_) async => http.Response(bad, 200));

        await expectLater(r.search('x'), throwsA(isA<BadResponseException>()));
      },
    );
  });
}
