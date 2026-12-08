import 'package:reading_tracker/core/storage/secure_store.dart';

/// A token in memory: no Keychain, no Keystore, no plugin.
class FakeSecureStore implements SecureStore {
  FakeSecureStore([this.token]);

  String? token;

  @override
  Future<void> saveToken(String t) async => token = t;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async => token = null;
}
