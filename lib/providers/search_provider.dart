import 'package:flutter/foundation.dart';
import '../models/song.dart';
import '../services/playlist_service.dart';
import '../utils/persian_normalizer.dart';

class SearchProvider extends ChangeNotifier {
  final PlaylistService playlist;
  String _query = '';
  List<Song> _results = [];

  SearchProvider(this.playlist) {
    playlist.addListener(_runSearch);
  }

  String get query => _query;
  List<Song> get results => _results;

  void setQuery(String q) {
    _query = q;
    _runSearch();
  }

  void _runSearch() {
    if (_query.trim().isEmpty) {
      _results = [];
      notifyListeners();
      return;
    }
    final q = PersianNormalizer.normalize(_query);
    _results = playlist.songs.where((s) {
      final hay =
          '${PersianNormalizer.normalize(s.title)} ${PersianNormalizer.normalize(s.artist)} ${PersianNormalizer.normalize(s.genre)}';
      return hay.contains(q);
    }).toList();
    notifyListeners();
  }
}