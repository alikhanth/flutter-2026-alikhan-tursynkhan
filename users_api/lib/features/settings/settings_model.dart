import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/env.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
      this._prefs, {
        required this._dark,
        this._city,
        this._avatarPath,
        this._debugHost,
      });

  final SharedPreferencesAsync _prefs;

  bool _dark;
  String? _city;
  String? _avatarPath;
  String? _debugHost;

  bool get dark => _dark;
  String? get city => _city;
  String? get avatarPath => _avatarPath;
  String? get debugHost => _debugHost;
  String get effectiveHost =>
      (kDebugMode && _debugHost != null) ? _debugHost! : Env.host;

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();
    await _prefs.setBool('darkMode', value);
  }

  Future<void> setCity(String? value) async {
    _city = value;
    notifyListeners();
    if (value == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', value);
    }
  }

  Future<void> setAvatarPath(String? value) async {
    _avatarPath = value;
    notifyListeners();
    if (value == null) {
      await _prefs.remove('avatarPath');
    } else {
      await _prefs.setString('avatarPath', value);
    }
  }

  Future<void> setDebugHost(String? value) async {
    final trimmed = value?.trim();
    _debugHost = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    notifyListeners();
    if (_debugHost == null) {
      await _prefs.remove('debugApiHost');
    } else {
      await _prefs.setString('debugApiHost', _debugHost!);
    }
  }
}