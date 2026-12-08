import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

/// My shelf on MockAPI: GET / POST (201) / PUT / DELETE (200 or 204).
class HttpShelfRepository implements ShelfRepository {
  HttpShelfRepository(this._api, {required this.path});

  final ApiClient _api;

  /// e.g. `/api/v1/shelf` — from Env, never typed here.
  final String path;

  @override
  Future<List<ShelfEntry>> getAll() async {
    final json = await _api.get(_api.uri(path));
    return _parse(
      'shelf',
      () => [
        for (final e in json as List<dynamic>)
          ShelfEntry.fromJson(e as Map<String, dynamic>),
      ],
    );
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    final json = await _api.get(_api.uri('$path/$id'));
    return _parse('shelf/$id', () => _entry(json));
  }

  @override
  Future<ShelfEntry> create(ShelfEntry draft) async {
    final json = await _api.post(_api.uri(path), draft.toCreateJson());
    return _parse('shelf (created)', () => _entry(json));
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    final json = await _api.put(_api.uri('$path/${entry.id}'), entry.toJson());
    return _parse('shelf/${entry.id}', () => _entry(json));
  }

  @override
  Future<void> delete(String id) => _api.delete(_api.uri('$path/$id'));

  ShelfEntry _entry(Object? json) =>
      ShelfEntry.fromJson(json as Map<String, dynamic>);

  /// A failed cast → BadResponseException naming the resource and field type.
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
