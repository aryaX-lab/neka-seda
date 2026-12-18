import 'package:hive_flutter/hive_flutter.dart';

class HiveInit {
  static const String settingsBox = 'settings';
  static const String indexBox = 'artists_index';
  static const String archivesBox = 'artist_archives';
  static const String favoritesBox = 'favorites';
  static const String historyBox = 'history';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(settingsBox);
    await Hive.openBox(indexBox);
    await Hive.openBox(archivesBox);
    await Hive.openBox(favoritesBox);
    await Hive.openBox(historyBox);
  }
}