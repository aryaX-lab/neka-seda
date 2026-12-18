import 'package:flutter/foundation.dart';
import 'hive_init.dart';
import '../models/user_playlist.dart';
import '../utils/constants.dart';

/// Stores favorites, play history, and user playlists locally.
class LibraryService extends ChangeNotifier {
  final Set<String> _favorites = {};
  final List<String> _history = []; // most-recent-first
  final Map<String, UserPlaylist> _playlists = {};

  Set<String> get favorites => _favorites;
  List<String> get history => _history;
  List<UserPlaylist> get playlists => _playlists.values.toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Future<void> load() async {
    _favorites.clear();
    final favRaw = HiveInit.favoritesBox.get('ids');
    if (favRaw is List) {
      for (final v in favRaw) {
        _favorites.add(v.toString());
      }
    }

    _history.clear();
    final histRaw = HiveInit.historyBox.get('ids');
    if (histRaw is List) {
      for (final v in histRaw) {
        _history.add(v.toString());
      }
    }

    _playlists.clear();
    for (final key in HiveInit.userPlaylistsBox.keys) {
      final raw = HiveInit.userPlaylistsBox.get(key);
      if (raw is Map) {
        final p = UserPlaylist.fromMap(Map<String, dynamic>.from(raw));
        _playlists[p.id] = p;
      }
    }
    notifyListeners();
  }

  bool isFavorite(String songId) => _favorites.contains(songId);

  Future<void> toggleFavorite(String songId) async {
    if (_favorites.contains(songId)) {
      _favorites.remove(songId);
    } else {
      _favorites.add(songId);
    }
    await HiveInit.favoritesBox.put('ids', _favorites.toList());
    notifyListeners();
  }

  Future<void> recordPlay(String songId) async {
    _history.remove(songId);
    _history.insert(0, songId);
    if (_history.length > AppConstants.maxHistoryEntries) {
      _history.removeRange(
          AppConstants.maxHistoryEntries, _history.length);
    }
    await HiveInit.historyBox.put('ids', _history);
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _history.clear();
    await HiveInit.historyBox.put('ids', _history);
    notifyListeners();
  }

  Future<UserPlaylist> createPlaylist(String name) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final p = UserPlaylist(
      id: id,
      name: name,
      songIds: [],
      createdAt: DateTime.now(),
    );
    _playlists[id] = p;
    await HiveInit.userPlaylistsBox.put(id, p.toMap());
    notifyListeners();
    return p;
  }

  Future<void> renamePlaylist(String id, String name) async {
    final p = _playlists[id];
    if (p == null) return;
    final updated = p.copyWith(name: name);
    _playlists[id] = updated;
    await HiveInit.userPlaylistsBox.put(id, updated.toMap());
    notifyListeners();
  }

  Future<void> deletePlaylist(String id) async {
    _playlists.remove(id);
    await HiveInit.userPlaylistsBox.delete(id);
    notifyListeners();
  }

  Future<void> addSongToPlaylist(String playlistId, String songId) async {
    final p = _playlists[playlistId];
    if (p == null) return;
    if (p.songIds.contains(songId)) return;
    final updated = p.copyWith(songIds: [...p.songIds, songId]);
    _playlists[playlistId] = updated;
    await HiveInit.userPlaylistsBox.put(playlistId, updated.toMap());
    notifyListeners();
  }

  Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    final p = _playlists[playlistId];
    if (p == null) return;
    final ids = p.songIds.where((e) => e != songId).toList();
    final updated = p.copyWith(songIds: ids);
    _playlists[playlistId] = updated;
    await HiveInit.userPlaylistsBox.put(playlistId, updated.toMap());
    notifyListeners();
  }

  UserPlaylist? playlistById(String id) => _playlists[id];
}