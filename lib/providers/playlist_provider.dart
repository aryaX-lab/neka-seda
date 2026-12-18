import 'package:flutter/material.dart';
import '../models/song.dart';
import '../models/artist.dart';
import '../models/artist_archive.dart';
import '../services/data_service.dart';

class PlaylistProvider extends ChangeNotifier {
  final DataService _dataService = DataService();
  String _baseUrl = '';
  final List<Artist> _artists = [];
  final Map<String, ArtistArchive> _archives = {};
  bool _isLoading = false;

  String get baseUrl => _baseUrl;
  List<Artist> get artists => _artists;
  bool get isLoading => _isLoading;

  // دریافت همه آهنگ‌ها از همه آرتیست‌ها
  List<Song> get allSongs {
    final songs = <Song>[];
    for (final archive in _archives.values) {
      songs.addAll(archive.songs);
    }
    return songs;
  }

  // فیلتر بر اساس ژانر
  List<Song> byGenre(String genre) {
    return allSongs.where((s) => s.genre == genre).toList();
  }

  // بارگذاری لیست آرتیست‌ها
  Future<void> loadArtists({bool force = false}) async {
    _isLoading = true;
    notifyListeners();
    try {
      _artists = await _dataService.fetchArtists(forceRefresh: force);
      if (_artists.isNotEmpty) {
        _baseUrl = _dataService.baseUrl;
      }
    } catch (e) {
      print('Error loading artists: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  // بارگذاری آرشیو یک آرتیست
  Future<ArtistArchive?> loadArchive(String artistId, {bool force = false}) async {
    try {
      final archive = await _dataService.fetchArchive(artistId, forceRefresh: force);
      _archives[artistId] = archive;
      notifyListeners();
      return archive;
    } catch (e) {
      print('Error loading archive for $artistId: $e');
      return null;
    }
  }

  // بارگذاری همه آرشیوها
  Future<void> loadAllArchives() async {
    for (final artist in _artists) {
      await loadArchive(artist.id);
    }
  }
}
