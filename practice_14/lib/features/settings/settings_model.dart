import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings live in shared_preferences. The initial values are read in
/// main() BEFORE runApp, so the first frame already has the right theme.
class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    this._city,
    this._avatarPath,
    this._devHost,
  });

  final SharedPreferencesAsync _prefs;

  static const darkKey = 'darkMode';
  static const cityKey = 'cityFilter';
  static const avatarKey = 'avatarPath';

  /// Debug builds only: a host a tester picked at runtime.
  static const devHostKey = 'devApiHost';

  bool _dark;
  String? _city;
  String? _avatarPath;
  String? _devHost;

  bool get dark => _dark;
  String? get city => _city;
  String? get avatarPath => _avatarPath;
  String? get devHost => _devHost;

  /// The screen first, the disk second: the UI must not wait for the disk.
  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners();
    await _prefs.setBool(darkKey, v);
  }

  /// null = "All cities" → the key is removed.
  Future<void> setCity(String? c) async {
    _city = c;
    notifyListeners();
    if (c == null) {
      await _prefs.remove(cityKey);
    } else {
      await _prefs.setString(cityKey, c);
    }
  }

  Future<void> setAvatarPath(String? path) async {
    _avatarPath = path;
    notifyListeners();
    if (path == null) {
      await _prefs.remove(avatarKey);
    } else {
      await _prefs.setString(avatarKey, path);
    }
  }

  /// null = back to the host baked into the build (Env.host).
  /// Read once in main(): takes effect after a restart.
  Future<void> setDevHost(String? host) async {
    _devHost = host;
    notifyListeners();
    if (host == null) {
      await _prefs.remove(devHostKey);
    } else {
      await _prefs.setString(devHostKey, host);
    }
  }
}
