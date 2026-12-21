import 'dart:async';
import 'dart:convert';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
// ignore: unused_import
import 'package:home_widget/home_widget.dart';
import 'package:hive/hive.dart';
import '../models/artist.dart';
import '../models/artist_archive.dart';
import '../models/song.dart';
import '../models/user_playlist.dart';
import '../services/core.dart';
import '../services/data_service.dart';
import '../services/hive_init.dart';
import '../utils/convert.dart';

class SettingsProvider extends ChangeNotifier {
  Box get _b => Hive.box(HiveInit.settingsBox);
  String get baseUrl { final v = _b.get('baseUrl'); return (v is String && v.trim().isNotEmpty) ? v.trim() : 'https://neka3da.s3.ir-central1.arvanstorage.ir'; }
  String get themeModeName { final v = _b.get('themeMode'); return v is String ? v : 'dark'; }
  bool get isAmoled => _b.get('amoled') == true;
  bool get dynamicColor => _b.get('dynamicColor') != false;
  bool get autoCacheFav => _b.get('autoCacheFav') == true;
  bool get visualizer => _b.get('visualizer') != false;
  int get cacheLimitMb { final v = _b.get('cacheLimitMb'); return v is int ? v : 500; }
  Future<void> set(String k, dynamic v) async { await _b.put(k, v); notifyListeners(); }
}

class LibraryProvider extends ChangeNotifier {
  Box get _fav => Hive.box(HiveInit.favoritesBox);
  Box get _hist => Hive.box(HiveInit.historyBox);
  Box get _pl => Hive.box(HiveInit.playlistsBox);
  Box get _sh => Hive.box('search_hist');
  bool isFavorite(String id) => _fav.containsKey(id);
  List<Song> get favorites {
    final l = <MapEntry<int, Song>>[];
    for (final k in _fav.keys) { final m = asMap(_fav.get(k)); final sm = asMap(m['song']); if (sm.isNotEmpty) l.add(MapEntry((m['ts'] as num?)?.toInt() ?? 0, Song.fromJson(sm))); }
    l.sort((a, b) => b.key.compareTo(a.key)); return l.map((e) => e.value).toList();
  }
  void toggleFavorite(Song s, {bool autoCache = false, String baseUrl = ''}) {
    if (_fav.containsKey(s.id)) { _fav.delete(s.id); }
    else {
      _fav.put(s.id, {'ts': DateTime.now().millisecondsSinceEpoch, 'song': s.toJson()});
      if (autoCache) CacheManager.instance.downloadInBackground(s, baseUrl);
    }
    notifyListeners();
  }
  void addHistory(Song s) {
    _hist.put(s.id, {'ts': DateTime.now().millisecondsSinceEpoch, 'song': s.toJson()});
    if (_hist.length > 60) { final ks = _hist.keys.toList(); ks.sort((a, b) => ((asMap(_hist.get(a))['ts'] as num?)?.toInt() ?? 0).compareTo((asMap(_hist.get(b))['ts'] as num?)?.toInt() ?? 0)); _hist.delete(ks.first); }
    notifyListeners();
  }
  List<Song> get recentSongs {
    final l = <MapEntry<int, Song>>[];
    for (final k in _hist.keys) { final m = asMap(_hist.get(k)); final sm = asMap(m['song']); if (sm.isNotEmpty) l.add(MapEntry((m['ts'] as num?)?.toInt() ?? 0, Song.fromJson(sm))); }
    l.sort((a, b) => b.key.compareTo(a.key)); return l.map((e) => e.value).toList();
  }
  List<String> get searchHistory => _sh.values.map((e) => e.toString()).toList().reversed.toList();
  void addSearch(String q) { if (q.trim().isEmpty) return; _sh.put(q.trim(), q.trim()); if (_sh.length > 12) _sh.delete(_sh.keys.first); notifyListeners(); }
  void clearSearch() { _sh.clear(); notifyListeners(); }
  List<UserPlaylist> get playlists => _pl.keys.map((k) => UserPlaylist.fromStorage(k.toString(), _pl.get(k))).toList();
  UserPlaylist? playlistById(String id) { final r = _pl.get(id); return r == null ? null : UserPlaylist.fromStorage(id, r); }
  String createPlaylist(String name) { final id = DateTime.now().microsecondsSinceEpoch.toString(); _pl.put(id, {'name': name, 'songs': <Map<String, dynamic>>[]}); notifyListeners(); return id; }
  void deletePlaylist(String id) { _pl.delete(id); notifyListeners(); }
  void renamePlaylist(String id, String n) { final m = asMap(_pl.get(id)); m['name'] = n; _pl.put(id, m); notifyListeners(); }
  void addToPlaylist(String id, Song s) { final m = asMap(_pl.get(id)); final l = asMapList(m['songs']); if (l.any((e) => e['id'] == s.id)) return; l.add(s.toJson()); m['songs'] = l; _pl.put(id, m); notifyListeners(); }
  void removeFromPlaylist(String id, String sid) { final m = asMap(_pl.get(id)); m['songs'] = asMapList(m['songs'])..removeWhere((e) => e['id'] == sid); _pl.put(id, m); notifyListeners(); }
  String exportPlaylists() => jsonEncode(playlists.map((p) => {'name': p.name, 'songs': p.songs.map((s) => s.toJson()).toList()}).toList());
  void importPlaylists(String raw) {
    final l = asMapList(jsonDecode(raw));
    for (final m in l) { final id = createPlaylist((m['name'] as String?) ?? 'واردشده'); for (final sm in asMapList(m['songs'])) { addToPlaylist(id, Song.fromJson(sm)); } }
    notifyListeners();
  }
}

class CatalogProvider extends ChangeNotifier {
  final DataService _data = DataService();
  final List<Artist> _artists = [];
  final Map<String, ArtistArchive> _archives = {};
  bool isLoading = false; String? error;
  String get baseUrl => _data.baseUrl;
  List<Artist> get artists => List.unmodifiable(_artists);
  List<Song> get allSongs { final o = <Song>[]; for (final a in _artists) { final ar = _archives[a.id]; if (ar != null) o.addAll(ar.songs); } return o; }
  List<Song> byGenre(String g) => allSongs.where((s) => s.genre == g).toList();
  Artist? artistById(String id) { for (final a in _artists) { if (a.id == id) return a; } return null; }
  ArtistArchive? archiveOf(String id) => _archives[id];
  Future<void> loadIndex({bool force = false}) async {
    isLoading = true; error = null; notifyListeners();
    try { final l = await _data.fetchArtists(forceRefresh: force); _artists..clear()..addAll(l); }
    catch (_) { error = 'خطا در دریافت فهرست هنرمندان. اتصال اینترنت را بررسی کنید.'; }
    isLoading = false; notifyListeners();
  }
  Future<void> loadArchive(Artist a, {bool force = false}) async {
    try { _archives[a.id] = await _data.fetchArchive(a, forceRefresh: force); notifyListeners(); }
    catch (_) { error = 'خطا در دریافت آهنگ‌های ${a.name}.'; notifyListeners(); }
  }
  Future<void> loadEverything({bool force = false}) async { await loadIndex(force: force); for (final a in List.of(_artists)) { await loadArchive(a, force: force); } }
}

class PlayerProvider extends ChangeNotifier {
  List<double> _equalizerBands = List.filled(10, 0.0);
  bool _autoEq = false;
  List<double> get equalizerBands => _equalizerBands;
  bool get autoEq => _autoEq;
  NekaSedaAudioHandler? _h; LibraryProvider? _lib; String? _error;
  bool get ready => _h != null;
  NekaSedaAudioHandler get handler => _h!;
  void attach(NekaSedaAudioHandler h, LibraryProvider lib) {
    if (_h != null) return; _h = h; _lib = lib;
    h.playbackState.listen((_) => notifyListeners());
    h.mediaItem.listen((_) => notifyListeners());
  }
  bool get isPlaying => _h?.playbackState.value.playing ?? false;
  bool get isBuffering { final s = _h?.playbackState.value.processingState; return s == AudioProcessingState.buffering || s == AudioProcessingState.loading; }
  Duration get position => _h?.player.position ?? Duration.zero;
  Duration get duration => _h?.player.duration ?? _h?.mediaItem.value?.duration ?? Duration.zero;
  Song? get currentSong => _h?.currentSong;
  List<Song> get queue => _h?.songs ?? [];
  bool get shuffle => _h?.shuffleEnabled ?? false;
  AppRepeatMode get repeatMode => _h?.repeatMode ?? AppRepeatMode.off;
  double get speed => _h?.player.speed ?? 1.0;
  DateTime? get sleepUntil => _h?.sleepUntil;
  bool isUnavailable(String id) => _h?.unavailable.contains(id) ?? false;
  String? takeError() { final e = _error; _error = null; return e; }
  Future<void> playSongs(List<Song> s, int i, String baseUrl) async {
    if (_h == null || s.isEmpty) return;
    final ok = await _h!.playSongs(s, i, baseUrl);
    if (ok) { _lib?.addHistory(s[i.clamp(0, s.length - 1)]); _error = null; } else { _error = 'این آهنگ موقتاً در دسترس نیست.'; }
    notifyListeners();
    _updateWidget();
  }
  void setEqualizerBands(List<double> bands) {
  _equalizerBands = bands;
  notifyListeners();
  // TODO: اعمال واقعی روی audio_session یا platform channel
}

void setAutoEq(bool value) {
  _autoEq = value;
  notifyListeners();
}

// Auto EQ بر اساس ژانر
void applyAutoEq(String? genre) {
  if (!_autoEq || genre == null) return;
  final presets = {
    'shotti': [4, 3, 2, 3, 0, -2, 2, 3, 4, 3], // Electronic
    'takdast': [3, 2, 1, 2, 0, -1, 0, 1, 2, 3], // Jazz
    'hamasi': [5, 4, 3, 2, 0, -1, 2, 3, 4, 5], // Rock
    'jaddei': [0, 2, 4, 5, 6, 5, 4, 2, 0, -2], // Pop
    'remix': [4, 3, 2, 3, 0, -2, 2, 3, 4, 3], // Electronic
  };
  final preset = presets[genre];
  if (preset != null) {
    _equalizerBands = preset.map((e) => e.toDouble()).toList();
    notifyListeners();
  }
}
  Future<void> resume(List<Song> all) async { await _h?.resume(all); notifyListeners(); }
  Future<void> playAt(int i) async => _h?.skipToQueueItem(i);
  Future<void> playPause() async { if (_h == null) return; if (isPlaying) { await _h!.pause(); } else { unawaited(_h!.play()); } }
  Future<void> next() async => _h?.skipToNext();
  Future<void> previous() async => _h?.skipToPrevious();
  Future<void> seek(Duration p) async => _h?.seek(p);
  Future<void> toggleShuffle() async { await _h?.toggleShuffle(); notifyListeners(); }
  Future<void> cycleRepeat() async { await _h?.cycleRepeat(); notifyListeners(); }
  Future<void> setSpeed(double s) async { await _h?.setSpeed(s); notifyListeners(); }
  Future<void> reorder(int a, int b) async { await _h?.reorderQueue(a, b); notifyListeners(); }
  Future<void> removeAt(int i) async { await _h?.removeFromQueue(i); notifyListeners(); }
  void setSleep(int m) { _h?.setSleepTimer(m); notifyListeners(); }
  void cancelSleep() { _h?.cancelSleepTimer(); notifyListeners(); }

  
  
  Future<void> _updateWidget() async {
    final song = currentSong;
    try {
      await HomeWidget.saveWidgetData<String>('title', song?.title ?? 'نکا صدا');
      await HomeWidget.saveWidgetData<String>('artist', song?.artist ?? '');
      await HomeWidget.saveWidgetData<bool>('isPlaying', isPlaying);
      await HomeWidget.updateWidget(androidName: 'NekaWidget');
    } catch (_) {}
  }
}