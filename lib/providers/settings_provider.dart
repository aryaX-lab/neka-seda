import 'package:flutter/material.dart';
import '../services/hive_init.dart';

class SettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  bool _amoled = false;
  bool _visualizer = true;
  bool _autoCacheFav = false;
  int _cacheCapMb = 500;
  List<double> _eqBands = List.filled(10, 0);
  bool _autoEq = false;
  bool _crossfade = false;
  int _crossfadeSec = 3;
  bool _normalization = false;
  bool _shakeToShuffle = false;
  bool _proximityVolume = false;

  ThemeMode get themeMode => _themeMode;
  bool get amoled => _amoled;
  bool get visualizer => _visualizer;
  bool get autoCacheFav => _autoCacheFav;
  int get cacheCapMb => _cacheCapMb;
  List<double> get eqBands => _eqBands;
  bool get autoEq => _autoEq;
  bool get crossfade => _crossfade;
  int get crossfadeSec => _crossfadeSec;
  bool get normalization => _normalization;
  bool get shakeToShuffle => _shakeToShuffle;
  bool get proximityVolume => _proximityVolume;

  SettingsProvider() {
    _themeMode = ThemeMode.values[(HiveInit.settings.get('themeMode', defaultValue: 0) as int).clamp(0, 2)];
    _amoled = HiveInit.settings.get('amoled', defaultValue: false) as bool;
    _visualizer = HiveInit.settings.get('visualizer', defaultValue: true) as bool;
    _autoCacheFav = HiveInit.settings.get('autoCacheFav', defaultValue: false) as bool;
    _cacheCapMb = HiveInit.settings.get('cacheCapMb', defaultValue: 500) as int;
    _eqBands = List<double>.from((HiveInit.settings.get('eqBands', defaultValue: List.filled(10, 0)) as List).map((e) => (e as num).toDouble()));
    _autoEq = HiveInit.settings.get('autoEq', defaultValue: false) as bool;
    _crossfade = HiveInit.settings.get('crossfade', defaultValue: false) as bool;
    _crossfadeSec = HiveInit.settings.get('crossfadeSec', defaultValue: 3) as int;
    _normalization = HiveInit.settings.get('normalization', defaultValue: false) as bool;
    _shakeToShuffle = HiveInit.settings.get('shakeToShuffle', defaultValue: false) as bool;
    _proximityVolume = HiveInit.settings.get('proximityVolume', defaultValue: false) as bool;
  }

  void setThemeMode(ThemeMode m) { _themeMode = m; HiveInit.settings.put('themeMode', m.index); notifyListeners(); }
  void setAmoled(bool v) { _amoled = v; HiveInit.settings.put('amoled', v); notifyListeners(); }
  void setVisualizer(bool v) { _visualizer = v; HiveInit.settings.put('visualizer', v); notifyListeners(); }
  void setAutoCacheFav(bool v) { _autoCacheFav = v; HiveInit.settings.put('autoCacheFav', v); notifyListeners(); }
  void setCacheCap(int v) { _cacheCapMb = v; HiveInit.settings.put('cacheCapMb', v); notifyListeners(); }
  void setEqBands(List<double> v) { _eqBands = v; HiveInit.settings.put('eqBands', v); notifyListeners(); }
  void setAutoEq(bool v) { _autoEq = v; HiveInit.settings.put('autoEq', v); notifyListeners(); }
  void setCrossfade(bool v) { _crossfade = v; HiveInit.settings.put('crossfade', v); notifyListeners(); }
  void setCrossfadeSec(int v) { _crossfadeSec = v; HiveInit.settings.put('crossfadeSec', v); notifyListeners(); }
  void setNormalization(bool v) { _normalization = v; HiveInit.settings.put('normalization', v); notifyListeners(); }
  void setShakeToShuffle(bool v) { _shakeToShuffle = v; HiveInit.settings.put('shakeToShuffle', v); notifyListeners(); }
  void setProximityVolume(bool v) { _proximityVolume = v; HiveInit.settings.put('proximityVolume', v); notifyListeners(); }
}