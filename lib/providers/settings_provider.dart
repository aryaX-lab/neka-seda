import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../services/hive_init.dart';
import '../utils/constants.dart';

class SettingsProvider extends ChangeNotifier {
  final _box = Hive.box(HiveInit.settingsBox);
  
  String get baseUrl => _box.get('baseUrl', defaultValue: AppConstants.defaultBaseUrl);
  ThemeMode get themeMode {
    final val = _box.get('themeMode', defaultValue: 'dark');
    return val == 'light' ? ThemeMode.light : val == 'amoled' ? ThemeMode.dark : ThemeMode.dark;
  }
  bool get isAmoled => _box.get('isAmoled', defaultValue: false);
  int get cacheLimitMb => _box.get('cacheLimitMb', defaultValue: 500);

  void setBaseUrl(String url) {
    _box.put('baseUrl', url);
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode, bool amoled) {
    _box.put('themeMode', mode == ThemeMode.light ? 'light' : 'dark');
    _box.put('isAmoled', amoled);
    notifyListeners();
  }

  void setCacheLimit(int mb) {
    _box.put('cacheLimitMb', mb);
    notifyListeners();
  }
}