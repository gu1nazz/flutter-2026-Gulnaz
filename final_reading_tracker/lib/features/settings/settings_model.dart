import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../shelf/reading_status.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    this._defaultFilter,
    this._avatarPath,
  });

  final SharedPreferencesAsync _prefs;

  static const darkKey = 'darkMode';
  static const filterKey = 'defaultShelfFilter';
  static const avatarKey = 'avatarPath';

  bool _dark;
  ReadingStatus? _defaultFilter;
  String? _avatarPath;

  bool get dark => _dark;

  ReadingStatus? get defaultFilter => _defaultFilter;
  String? get avatarPath => _avatarPath;

  static ReadingStatus? parseFilter(String? name) =>
      name == null ? null : ReadingStatus.fromName(name);

  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners();
    await _prefs.setBool(darkKey, v);
  }

  Future<void> setDefaultFilter(ReadingStatus? f) async {
    _defaultFilter = f;
    notifyListeners();
    if (f == null) {
      await _prefs.remove(filterKey);
    } else {
      await _prefs.setString(filterKey, f.name);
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
}
