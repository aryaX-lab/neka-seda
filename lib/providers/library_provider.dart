import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/song.dart';
import '../services/hive_init.dart';

class LibraryProvider extends ChangeNotifier {
  final _favBox = Hive.box(HiveInit.favoritesBox);
  final _histBox = Hive.box(HiveInit.historyBox);

  List<String> get favorites => _favBox.keys.map((e) => e.toString()).toList();
  List<String> get history => _histBox.keys.map((e) => e.toString()).toList();

  bool isFavorite(String songId) => _favBox.containsKey(songId);

  void toggleFavorite(String songId) {
    if (isFavorite(songId)) {
      _favBox.delete(songId);
    } else {
      _favBox.put(songId, true);
    }
    notifyListeners();
  }

  void addToHistory(String songId) {
    _histBox.put(songId, DateTime.now().millisecondsSinceEpoch);
    notifyListeners();
  }
}