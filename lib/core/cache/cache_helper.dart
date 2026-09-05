import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'pref_keys.dart';

/// Single source for local persistence. Call CacheHelper.init() in main().
abstract final class CacheHelper {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static SharedPreferences get _p {
    if (_prefs == null) throw StateError('CacheHelper.init() not called');
    return _prefs!;
  }

  static String getString(String key, [String fallback = '']) =>
      _p.getString(key) ?? fallback;

  static bool getBool(String key, [bool fallback = false]) =>
      _p.getBool(key) ?? fallback;

  static Future<void> setString(String key, String value) =>
      _p.setString(key, value);

  static Future<void> setBool(String key, bool value) =>
      _p.setBool(key, value);

  static Future<void> clear() => _p.clear();

  static Future<String> getOrCreateDeviceId() async {
    var id = getString(PrefKeys.deviceId);
    if (id.isEmpty) {
      id = _generateDeviceId();
      await setString(PrefKeys.deviceId, id);
    }
    return id;
  }

  static String _generateDeviceId() {
    final ts = DateTime.now().millisecondsSinceEpoch.toRadixString(16);
    final rand = Random().nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return 'FS-$ts-$rand';
  }
}