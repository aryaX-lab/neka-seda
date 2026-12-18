import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../services/hive_init.dart';
import '../utils/constants.dart';

class SettingsProvider extends ChangeNotifier {
  Box get _box => Hive.box(HiveInit.settingsBox);

  String get baseUrl {
    final v = _box.get('baseUrl');
    return (v is String && v.trim().isNotEmpty)
        ? v.trim()
        : AppConstants.defaultBaseUrl;
  }

  String get themeModeName {
    final v = _box.get('themeMode');
    return v is String ? v : 'dark';
  }

  ThemeMode get themeMode {
    final m = themeModeName;
    if (m == 'light') return ThemeMode.light;
    if (m == 'system') return ThemeMode.system;
    return ThemeMode.dark;
  }

  bool get isAmoled => _box.get('amoled') == true;

  int get cacheLimitMb {
    final v = _box.get('cacheLimitMb');
    return v is int ? v : 500;
  }

  Future<void> setBaseUrl(String url) async {
    await _box.put('baseUrl', url.trim());
    notifyListeners();
  }

  Future<void> setThemeModeName(String m) async {
    await _box.put('themeMode', m);
    notifyListeners();
  }

  Future<void> setAmoled(bool v) async {
    await _box.put('amoled', v);
    notifyListeners();
  }

  Future<void> setCacheLimitMb(int v) async {
    await _box.put('cacheLimitMb', v);
    notifyListeners();
  }
}