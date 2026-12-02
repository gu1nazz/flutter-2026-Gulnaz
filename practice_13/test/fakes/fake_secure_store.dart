import 'package:users_api/core/storage/secure_store.dart';

/// No Keychain, no Keystore, no platform channel: a token in memory.
class FakeSecureStore implements SecureStore {
  FakeSecureStore([this._token]);

  String? _token;

  @override
  Future<void> saveToken(String token) async {
    _token = token;
  }

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> clear() async {
    _token = null;
  }
}
