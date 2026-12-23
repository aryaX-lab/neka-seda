import 'package:hive_flutter/hive_flutter.dart';
class HiveInit {
  static late Box settings,favorites,playlists,stats,cache,notifications,history,overrides;
  static Future<void> init() async{
    await Hive.initFlutter();
    settings=await Hive.openBox('settings'); favorites=await Hive.openBox('favorites');
    playlists=await Hive.openBox('playlists'); stats=await Hive.openBox('stats');
    cache=await Hive.openBox('cache'); notifications=await Hive.openBox('notifications');
    history=await Hive.openBox('history'); overrides=await Hive.openBox('overrides');
  }
}