import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

// main.dart creates the Client through this export, so that
// `grep -rl "package:http" lib/` lists only core/api and *_repository.dart.
export 'package:http/http.dart' show Client;

/// The single place that talks to the network: Uri.https, headers (with the
/// token), a 10-second timeout, status codes, JSON decoding and logging.
/// Repositories get decoded JSON or an [ApiException] — never a Response.
class ApiClient {
  ApiClient(this._client, {required this.host, this.store});

  final http.Client _client;
  final String host;

  /// null for a public API: no Authorization header at all.
  final SecureStore? store;

  static const timeout = Duration(seconds: 10);

  /// Builds an address. Never string concatenation.
  Uri uri(String path, [Map<String, String>? query]) =>
      Uri.https(host, path, query);

  Future<dynamic> get(Uri uri) =>
      _request('GET', uri, (h) => _client.get(uri, headers: h), {200});

  /// A create: the server must answer 201.
  Future<dynamic> post(Uri uri, Object body) => _request(
        'POST',
        uri,
        (h) => _client.post(uri, headers: _json(h), body: jsonEncode(body)),
        {201},
      );

  Future<dynamic> put(Uri uri, Object body) => _request(
        'PUT',
        uri,
        (h) => _client.put(uri, headers: _json(h), body: jsonEncode(body)),
        {200},
      );

  Future<void> delete(Uri uri) =>
      _request('DELETE', uri, (h) => _client.delete(uri, headers: h), {
        200,
        204,
      });

  Map<String, String> _json(Map<String, String> h) =>
      {...h, 'Content-Type': 'application/json; charset=utf-8'};

  /// The token is added here and only here: no repository and no screen
  /// ever sees it.
  Future<Map<String, String>> _headers() async => {
        'Accept': 'application/json',
        if (await store?.readToken() case final t?) 'Authorization': 'Bearer $t',
      };

  Future<dynamic> _request(
    String method,
    Uri uri,
    Future<http.Response> Function(Map<String, String> headers) call,
    Set<int> expected,
  ) async {
    final headers = await _headers();
    final response = await _send(method, uri, () => call(headers));
    _check(response, expected);
    return response.statusCode == 204 || response.bodyBytes.isEmpty
        ? null
        : _decode(response);
  }

  Future<http.Response> _send(
    String method,
    Uri uri,
    Future<http.Response> Function() call,
  ) async {
    final watch = Stopwatch()..start();
    try {
      final response = await call().timeout(timeout);
      // Method, path, status, time — never the headers (the token!).
      if (kDebugMode) {
        log(
          '$method ${uri.path} → ${response.statusCode} '
          'in ${watch.elapsedMilliseconds} ms',
          name: 'api',
        );
      }
      return response;
    } on SocketException catch (e) {
      _logError(method, uri, e);
      throw const NoConnectionException();
    } on TimeoutException catch (e) {
      _logError(method, uri, e);
      throw const NoConnectionException();
    } on http.ClientException catch (e) {
      // On web there is no SocketException: network failures arrive here.
      _logError(method, uri, e);
      throw const NoConnectionException();
    }
  }

  void _logError(String method, Uri uri, Object e) {
    if (kDebugMode) log('$method ${uri.path} failed: $e', name: 'api');
  }

  void _check(http.Response r, Set<int> expected) {
    final status = r.statusCode;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    if (status >= 400) throw RequestRejectedException(status);
    if (!expected.contains(status)) {
      throw BadResponseException('expected $expected, got $status');
    }
  }

  dynamic _decode(http.Response r) {
    try {
      return jsonDecode(utf8.decode(r.bodyBytes));
    } on FormatException catch (e) {
      throw BadResponseException('not JSON: ${e.message}');
    }
  }
}
