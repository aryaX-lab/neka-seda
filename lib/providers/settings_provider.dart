import 'package:flutter/material.dart'; import '../services/hive_init.dart';
class SettingsProvider extends ChangeNotifier {
  ThemeMode themeMode=ThemeMode.dark; bool amoled=false,visualizer=true,autoCacheFav=false,autoEq=false,crossfade=false;
  List<double> eqBands=List.filled(10,0); int cacheCapMb=500;
  SettingsProvider(){ final b=HiveInit.settings; themeMode=ThemeMode.values[(b.get('themeMode',defaultValue:2) as int)]; amoled=b.get('amoled',defaultValue:false) as bool; visualizer=b.get('visualizer',defaultValue:true) as bool; autoCacheFav=b.get('autoCacheFav',defaultValue:false) as bool; autoEq=b.get('autoEq',defaultValue:false) as bool; crossfade=b.get('crossfade',defaultValue:false) as bool; cacheCapMb=b.get('cacheCapMb',defaultValue:500) as int; final eb=b.get('eqBands'); if(eb is List) eqBands=List<double>.from(eb.map((e)=>(e as num).toDouble())); }
  void _save(){ HiveInit.settings.put('themeMode',themeMode.index); HiveInit.settings.put('amoled',amoled); HiveInit.settings.put('visualizer',visualizer); HiveInit.settings.put('autoCacheFav',autoCacheFav); HiveInit.settings.put('autoEq',autoEq); HiveInit.settings.put('crossfade',crossfade); HiveInit.settings.put('cacheCapMb',cacheCapMb); HiveInit.settings.put('eqBands',eqBands); }
  void setThemeMode(ThemeMode m){ themeMode=m; _save(); notifyListeners(); }
  void setAmoled(bool v){ amoled=v; _save(); notifyListeners(); }
  void setVisualizer(bool v){ visualizer=v; _save(); notifyListeners(); }
  void setAutoCacheFav(bool v){ autoCacheFav=v; _save(); notifyListeners(); }
  void setAutoEq(bool v){ autoEq=v; _save(); notifyListeners(); }
  void setCrossfade(bool v){ crossfade=v; _save(); notifyListeners(); }
  void setCacheCap(int v){ cacheCapMb=v; _save(); notifyListeners(); }
  void setEqBands(List<double> b){ eqBands=b; _save(); notifyListeners(); }
}