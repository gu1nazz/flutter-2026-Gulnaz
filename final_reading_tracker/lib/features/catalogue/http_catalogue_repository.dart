import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'book_summary.dart';
import 'catalogue_cache.dart';
import 'catalogue_repository.dart';
import 'work.dart';

class HttpCatalogueRepository implements CatalogueRepository {
  HttpCatalogueRepository(this._api, this._cache);

  final ApiClient _api;
  final CatalogueCache _cache;

  static const _fields =
      'key,title,author_name,first_publish_year,cover_i,edition_count';

  @override
  Future<CatalogueResult> search(String query) async {
    try {
      final json = await _api.get(
        _api.uri('/search.json', {
          'q': query,
          'limit': '20',
          'fields': _fields,
        }),
      );
      final items = _parse('search', () {
        final docs = (json as Map<String, dynamic>)['docs'] as List<dynamic>;
        return [
          for (final d in docs) BookSummary.fromJson(d as Map<String, dynamic>),
        ];
      });
      await _cache.save(query, items);
      return (items: items, fromCache: false);
    } on NoConnectionException {
      final cached = await _cache.load();
      if (cached == null) rethrow; // no cache → the honest offline view
      return (items: cached, fromCache: true);
    }
  }

  @override
  Future<Work> getWork(String key) async {
    final json = await _api.get(_api.uri('$key.json'));
    return _parse(
      'work $key',
      () => Work.fromJson(json as Map<String, dynamic>),
    );
  }

  T _parse<T>(String where, T Function() parse) {
    try {
      return parse();
    } on TypeError catch (e) {
      throw BadResponseException('$where: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$where: ${e.message}');
    }
  }
}
