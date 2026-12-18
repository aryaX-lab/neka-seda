import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/song.dart';
import '../models/user_playlist.dart';
import '../services/hive_init.dart';
import '../utils/convert.dart';

class LibraryProvider extends ChangeNotifier {
  Box get _fav => Hive.box(HiveInit.favoritesBox);
  Box get _hist => Hive.box(HiveInit.historyBox);
  Box get _pl => Hive.box(HiveInit.playlistsBox);

  bool isFavorite(String id) => _fav.containsKey(id);

  List<Song> get favorites {
    final items = <MapEntry<int, Song>>[];
    for (final k in _fav.keys.toList()) {
      final m = asMap(_fav.get(k));
      final songMap = asMap(m['song']);
      if (songMap.isNotEmpty) {
        items.add(MapEntry((m['ts'] as num?)?.toInt() ?? 0, Song.fromJson(songMap)));
      }
    }
    items.sort((a, b) => b.key.compareTo(a.key));
    return items.map((e) => e.value).toList();
  }

  void toggleFavorite(Song song) {
    if (_fav.containsKey(song.id)) {
      _fav.delete(song.id);
    } else {
      _fav.put(song.id, {
        'ts': DateTime.now().millisecondsSinceEpoch,
        'song': song.toJson(),
      });
    }
    notifyListeners();
  }

  void addHistory(Song song) {
    _hist.put(song.id, {
      'ts': DateTime.now().millisecondsSinceEpoch,
      'song': song.toJson(),
    });
    if (_hist.length > 50) {
      final keys = _hist.keys.toList();
      keys.sort((a, b) {
        final ta = (asMap(_hist.get(a))['ts'] as num?)?.toInt() ?? 0;
        final tb = (asMap(_hist.get(b))['ts'] as num?)?.toInt() ?? 0;
        return ta.compareTo(tb);
      });
      _hist.delete(keys.first);
    }
    notifyListeners();
  }

  List<Song> get recentSongs {
    final items = <MapEntry<int, Song>>[];
    for (final k in _hist.keys.toList()) {
      final m = asMap(_hist.get(k));
      final songMap = asMap(m['song']);
      if (songMap.isNotEmpty) {
        items.add(MapEntry((m['ts'] as num?)?.toInt() ?? 0, Song.fromJson(songMap)));
      }
    }
    items.sort((a, b) => b.key.compareTo(a.key));
    return items.map((e) => e.value).toList();
  }

  List<UserPlaylist> get playlists {
    return _pl.keys
        .map((k) => UserPlaylist.fromStorage(k.toString(), _pl.get(k)))
        .toList();
  }

  UserPlaylist? playlistById(String id) {
    final raw = _pl.get(id);
    if (raw == null) return null;
    return UserPlaylist.fromStorage(id, raw);
  }

  String createPlaylist(String name) {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    _pl.put(id, {'name': name, 'songs': <Map<String, dynamic>>[]});
    notifyListeners();
    return id;
  }

  void deletePlaylist(String id) {
    _pl.delete(id);
    notifyListeners();
  }

  void renamePlaylist(String id, String name) {
    final raw = _pl.get(id);
    if (raw == null) return;
    final m = asMap(raw);
    m['name'] = name;
    _pl.put(id, m);
    notifyListeners();
  }

  void addToPlaylist(String id, Song song) {
    final raw = _pl.get(id);
    if (raw == null) return;
    final m = asMap(raw);
    final songs = asMapList(m['songs']);
    if (songs.any((s) => s['id'] == song.id)) return;
    songs.add(song.toJson());
    m['songs'] = songs;
    _pl.put(id, m);
    notifyListeners();
  }

  void removeFromPlaylist(String id, String songId) {
    final raw = _pl.get(id);
    if (raw == null) return;
    final m = asMap(raw);
    final songs = asMapList(m['songs'])
      ..removeWhere((s) => s['id'] == songId);
    m['songs'] = songs;
    _pl.put(id, m);
    notifyListeners();
  }
}