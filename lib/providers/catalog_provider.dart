import 'package:flutter/foundation.dart';
import '../models/song.dart';
import '../models/artist.dart';
import '../services/data_service.dart';
import '../core/constants/app_constants.dart';

class CatalogProvider extends ChangeNotifier {
  final DataService _svc = DataService();
  List<Artist> artists = [];
  Map<String, List<Song>> byArtist = {};
  List<Song> allSongs = [];
  bool loading = false;
  String? error;
  String baseUrl = AppConstants.defaultBaseUrl;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      artists = await _svc.fetchIndex(baseUrl);
      byArtist = {};
      allSongs = [];
      for (final a in artists) {
        final songs = await _svc.fetchArchive(baseUrl, a.archive);
        byArtist[a.id] = songs;
        allSongs.addAll(songs);
      }
      if (allSongs.isEmpty) {
        error = 'فهرست خالی است';
      }
    } catch (e) {
      error = 'خطا در دریافت فهرست: $e';
    }
    loading = false;
    notifyListeners();
  }

  List<Song> byGenre(String g) => allSongs.where((s) => s.genre == g).toList();
  List<Song> search(String q) {
    final t = q.trim().toLowerCase();
    if (t.isEmpty) return [];
    return allSongs.where((s) =>
      s.title.toLowerCase().contains(t) ||
      s.artist.toLowerCase().contains(t)
    ).toList();
  }
}