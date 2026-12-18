import 'package:hive_flutter/hive_flutter.dart';

class HiveInit {
  static const String settingsBox = 'settings';
  static const String indexBox = 'index_cache';
  static const String archivesBox = 'archives_cache';
  static const String favoritesBox = 'favorites';
  static const String historyBox = 'history';
  static const String playlistsBox = 'user_playlists';
  static const String cacheMetaBox = 'cache_meta';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(settingsBox);
    await Hive.openBox(indexBox);
    await Hive.openBox(archivesBox);
    await Hive.openBox(favoritesBox);
    await Hive.openBox(historyBox);
    await Hive.openBox(playlistsBox);
    await Hive.openBox(cacheMetaBox);
  }
}