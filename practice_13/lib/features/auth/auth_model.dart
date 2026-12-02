import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

class InvalidCredentialsException implements Exception {
  const InvalidCredentialsException();

  @override
  String toString() => 'InvalidCredentialsException';
}


class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {this._token});

  final SecureStore _store;
  String? _token;
  bool busy = false;

  bool get signedIn => _token != null;

  String? get token => _token;

  Future<void> login(String email, String password) async {
    busy = true;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (password.length < 8) throw const InvalidCredentialsException();
      final t = 'tok_${email.hashCode}';
      await _store.saveToken(t);
      _token = t;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    notifyListeners();
  }
}
