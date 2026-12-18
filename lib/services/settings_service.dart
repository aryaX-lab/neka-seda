import 'package:flutter/material.dart';
import 'hive_init.dart';
import '../utils/constants.dart';

/// Persists user-facing settings (baseUrl, theme, amoled, cache limit).
class SettingsService extends ChangeNotifier {
  String _baseUrl = AppConstants.defaultBaseUrl;
  ThemeMode _themeMode = ThemeMode.dark;
  bool _amoled = false;
  int _cacheLimitMb = AppConstants.defaultCacheLimitMb;

  String get baseUrl => _baseUrl;
  ThemeMode get themeMode => _themeMode;
  bool get amoled => _amoled;
  int get cacheLimitMb => _cacheLimitMb;

  Future<void> load() async {
    final box = HiveInit.settingsBox;
    _baseUrl =
        (box.get(AppConstants.keyBaseUrl) ?? AppConstants.defaultBaseUrl)
            .toString();
    final tm = (box.get(AppConstants.keyThemeMode) ?? 'dark').toString();
    _themeMode = tm == 'light'
        ? ThemeMode.light
        : tm == 'system'
            ? ThemeMode.system
            : ThemeMode.dark;
    _amoled = box.get(AppConstants.keyAmoled) == true;
    final cl = box.get(AppConstants.keyCacheLimitMb);
    _cacheLimitMb = (cl is num)
        ? cl.toInt()
        : int.tryParse('$cl') ?? AppConstants.defaultCacheLimitMb;
    notifyListeners();
  }

  Future<void> setBaseUrl(String url) async {
    var u = url.trim();
    if (u.isNotEmpty && !u.startsWith('http://') && !u.startsWith('https://')) {
      u = 'https://$u';
    }
    _baseUrl = u;
    await HiveInit.settingsBox.put(AppConstants.keyBaseUrl, u);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await HiveInit.settingsBox.put(AppConstants.keyThemeMode, mode.name);
    notifyListeners();
  }

  Future<void> setAmoled(bool value) async {
    _amoled = value;
    await HiveInit.settingsBox.put(AppConstants.keyAmoled, value);
    notifyListeners();
  }

  Future<void> setCacheLimitMb(int mb) async {
    _cacheLimitMb = mb.clamp(64, 8192);
    await HiveInit.settingsBox
        .put(AppConstants.keyCacheLimitMb, _cacheLimitMb);
    notifyListeners();
  }
}