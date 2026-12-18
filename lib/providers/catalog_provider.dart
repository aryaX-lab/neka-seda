import 'package:flutter/foundation.dart';
import '../models/artist.dart';
import '../models/artist_archive.dart';
import '../models/song.dart';
import '../services/data_service.dart';

class CatalogProvider extends ChangeNotifier {
  final DataService _data = DataService();
  final List<Artist> _artists = [];
  final Map<String, ArtistArchive> _archives = {};
  bool isLoading = false;
  String? error;

  String get baseUrl => _data.baseUrl;
  List<Artist> get artists => List.unmodifiable(_artists);

  List<Song> get allSongs {
    final out = <Song>[];
    for (final a in _artists) {
      final ar = _archives[a.id];
      if (ar != null) out.addAll(ar.songs);
    }
    return out;
  }

  List<Song> byGenre(String genre) =>
      allSongs.where((s) => s.genre == genre).toList();

  Artist? artistById(String id) {
    for (final a in _artists) {
      if (a.id == id) return a;
    }
    return null;
  }

  ArtistArchive? archiveOf(String id) => _archives[id];

  Future<void> loadIndex({bool force = false}) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final list = await _data.fetchArtists(forceRefresh: force);
      _artists
        ..clear()
        ..addAll(list);
    } catch (_) {
      error = 'خطا در دریافت فهرست هنرمندان. اتصال اینترنت را بررسی کنید.';
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> loadArchive(Artist artist, {bool force = false}) async {
    try {
      final ar = await _data.fetchArchive(artist, forceRefresh: force);
      _archives[artist.id] = ar;
      notifyListeners();
    } catch (_) {
      error = 'خطا در دریافت آهنگ‌های ${artist.name}.';
      notifyListeners();
    }
  }

  Future<void> loadEverything({bool force = false}) async {
    await loadIndex(force: force);
    for (final a in List<Artist>.of(_artists)) {
      await loadArchive(a, force: force);
    }
  }
}