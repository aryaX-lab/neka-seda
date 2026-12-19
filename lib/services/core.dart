import 'dart:async';
import 'dart:io';
import 'package:audio_service/audio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import '../models/song.dart';
import '../utils/convert.dart';
import 'hive_init.dart';

enum AppRepeatMode { off, all, one }

class PlaybackStore {
  static Box get _b => Hive.box(HiveInit.settingsBox);
  static void save(List<String> ids, int index, int posMs) { _b.put('resume', {'ids': ids, 'index': index, 'pos': posMs}); }
  static Map<String, dynamic>? load() { final v = _b.get('resume'); return v == null ? null : asMap(v); }
  static void clear() => _b.delete('resume');
}

class StatsService {
  static Box get _b => Hive.box('stats');
  static Box get _d => Hive.box('stats_daily');

  static String _dayKey([DateTime? t]) {
    final d = t ?? DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  static void recordPlay(String id, String title, String artist) {
    final m = asMap(_b.get(id));
    m['plays'] = ((m['plays'] as num?)?.toInt() ?? 0) + 1;
    m['title'] = title; m['artist'] = artist;
    _b.put(id, m);
    final k = _dayKey();
    final dm = asMap(_d.get(k));
    dm['plays'] = ((dm['plays'] as num?)?.toInt() ?? 0) + 1;
    _d.put(k, dm);
  }

  static final Map<String, int> _pending = {};
  static void addMs(String id, int ms) {
    _pending[id] = (_pending[id] ?? 0) + ms;
    if ((_pending[id] ?? 0) >= 5000) flush();
  }
  static void flush() {
    if (_pending.isEmpty) return;
    final k = _dayKey();
    final dm = asMap(_d.get(k));
    var dayAdd = 0;
    _pending.forEach((id, ms) {
      final m = asMap(_b.get(id));
      m['ms'] = ((m['ms'] as num?)?.toInt() ?? 0) + ms;
      _b.put(id, m);
      dayAdd += ms;
    });
    dm['ms'] = ((dm['ms'] as num?)?.toInt() ?? 0) + dayAdd;
    _d.put(k, dm);
    _pending.clear();
  }
  static int totalMs() {
    var t = 0;
    for (final k in _b.keys) { t += (asMap(_b.get(k))['ms'] as num?)?.toInt() ?? 0; }
    return t;
  }

  static List<Map<String, dynamic>> top({int by = 0}) {
    final l = <Map<String, dynamic>>[];
    for (final k in _b.keys) { final m = asMap(_b.get(k)); m['id'] = k; l.add(m); }
    l.sort((a, b) => by == 0
        ? ((b['plays'] as num?)?.toInt() ?? 0).compareTo((a['plays'] as num?)?.toInt() ?? 0)
        : ((b['ms'] as num?)?.toInt() ?? 0).compareTo((a['ms'] as num?)?.toInt() ?? 0));
    return l;
  }

  static int todayMs() => (asMap(_d.get(_dayKey()))['ms'] as num?)?.toInt() ?? 0;
  static int todayPlays() => (asMap(_d.get(_dayKey()))['plays'] as num?)?.toInt() ?? 0;

  static List<MapEntry<String, int>> lastDays(int n) {
    final out = <MapEntry<String, int>>[];
    for (var i = n - 1; i >= 0; i--) {
      final d = DateTime.now().subtract(Duration(days: i));
      final k = _dayKey(d);
      out.add(MapEntry(k, (asMap(_d.get(k))['ms'] as num?)?.toInt() ?? 0));
    }
    return out;
  }

  static int streak() {
    var s = 0;
    var d = DateTime.now();
    while (true) {
      final m = asMap(_d.get(_dayKey(d)));
      final active = ((m['ms'] as num?)?.toInt() ?? 0) > 0 || ((m['plays'] as num?)?.toInt() ?? 0) > 0;
      if (!active) break;
      s++;
      d = d.subtract(const Duration(days: 1));
    }
    return s;
  }

  static List<Map<String, dynamic>> days() {
    final l = <Map<String, dynamic>>[];
    for (final k in _d.keys) { final m = asMap(_d.get(k)); m['day'] = k; l.add(m); }
    l.sort((a, b) => (b['day'] as String).compareTo(a['day'] as String));
    return l;
  }
}

class NotificationCenter {
  static Box get _b => Hive.box('notif');
  static void push(String title, String body, String type) {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    _b.put(id, {'title': title, 'body': body, 'type': type, 'ts': DateTime.now().millisecondsSinceEpoch, 'read': false});
    if (_b.length > 100) _b.delete(_b.keys.first);
  }
  static List<Map<String, dynamic>> all() {
    final l = <Map<String, dynamic>>[];
    for (final k in _b.keys) { final m = asMap(_b.get(k)); m['id'] = k; l.add(m); }
    l.sort((a, b) => ((b['ts'] as num?)?.toInt() ?? 0).compareTo((a['ts'] as num?)?.toInt() ?? 0));
    return l;
  }
  static int unread() => all().where((m) => m['read'] != true).length;
  static void markAll() { for (final k in _b.keys) { final m = asMap(_b.get(k)); m['read'] = true; _b.put(k, m); } }
  static void clear() => _b.clear();
}

class CacheManager {
  CacheManager._();
  static final CacheManager instance = CacheManager._();
  final Dio _dio = Dio();
  final Set<String> _downloading = {};
  Directory? _dir;
  Box get _meta => Hive.box(HiveInit.cacheMetaBox);
  Box get _settings => Hive.box(HiveInit.settingsBox);

  Future<void> init() async {
    final base = await getApplicationSupportDirectory();
    _dir = Directory('${base.path}/audio_cache');
    if (!await _dir!.exists()) await _dir!.create(recursive: true);
    for (final k in _meta.keys.toList()) { final m = asMap(_meta.get(k)); if (m['status'] == 'downloading') { m['status'] = 'notCached'; await _meta.put(k, m); } }
  }
  String statusOf(String id) => (asMap(_meta.get(id))['status'] as String?) ?? 'notCached';
  List<Map<String, dynamic>> cached() {
    final l = <Map<String, dynamic>>[];
    for (final k in _meta.keys) { final m = asMap(_meta.get(k)); if (m['status'] == 'cached') { m['id'] = k; l.add(m); } }
    l.sort((a, b) => ((b['ts'] as num?)?.toInt() ?? 0).compareTo((a['ts'] as num?)?.toInt() ?? 0));
    return l;
  }
  String? localPathIfCached(String id) {
    final m = asMap(_meta.get(id)); if (m['status'] != 'cached') return null;
    final p = m['path'] as String?; if (p == null) return null;
    return File(p).existsSync() ? p : null;
  }
  void touch(String id) { final m = asMap(_meta.get(id)); m['ts'] = DateTime.now().millisecondsSinceEpoch; _meta.put(id, m); }

  Future<bool> download(Song song, String baseUrl) async {
    if (_dir == null || _downloading.contains(song.id)) return false;
    if (localPathIfCached(song.id) != null) return true;
    _downloading.add(song.id);
    await _meta.put(song.id, {'status': 'downloading', 'title': song.title, 'artist': song.artist});
    final tmp = '${_dir!.path}/${song.id}.part'; final dest = '${_dir!.path}/${song.id}.mp3';
    try {
      await _dio.download(song.absoluteAudioUrl(baseUrl), tmp);
      await File(tmp).rename(dest);
      final size = await File(dest).length();
      await _meta.put(song.id, {'status': 'cached', 'path': dest, 'size': size, 'title': song.title, 'artist': song.artist, 'ts': DateTime.now().millisecondsSinceEpoch});
      NotificationCenter.push('دانلود کامل شد', song.title, 'download');
      await _enforceLimit(); return true;
    } catch (_) {
      await _meta.put(song.id, {'status': 'failed', 'title': song.title, 'artist': song.artist});
      NotificationCenter.push('دانلود ناموفق', song.title, 'error');
      try { final f = File(tmp); if (await f.exists()) await f.delete(); } catch (_) {}
      return false;
    } finally { _downloading.remove(song.id); }
  }
  void downloadInBackground(Song s, String b) { unawaited(download(s, b)); }
  Future<int> totalBytes() async { var t = 0; for (final m in cached()) { t += (m['size'] as num?)?.toInt() ?? 0; } return t; }
  Future<void> _enforceLimit() async {
    final limit = ((_settings.get('cacheLimitMb') as num?)?.toInt() ?? 500) * 1024 * 1024;
    final e = cached(); var total = 0; for (final m in e) { total += (m['size'] as num?)?.toInt() ?? 0; }
    if (total <= limit) return;
    e.sort((a, b) => ((a['ts'] as num?)?.toInt() ?? 0).compareTo((b['ts'] as num?)?.toInt() ?? 0));
    for (final m in e) { if (total <= (limit * .8).toInt()) break; await deleteSong(m['id'] as String); total -= (m['size'] as num?)?.toInt() ?? 0; }
  }
  Future<void> deleteSong(String id) async {
    final m = asMap(_meta.get(id)); final p = m['path'] as String?;
    if (p != null) { try { final f = File(p); if (await f.exists()) await f.delete(); } catch (_) {} }
    await _meta.delete(id);
  }
  Future<void> clearAll() async {
    if (_dir != null && await _dir!.exists()) { await _dir!.delete(recursive: true); await _dir!.create(recursive: true); }
    await _meta.clear();
  }
}

class NekaSedaAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  final AudioPlayer player = AudioPlayer();
  final Set<String> unavailable = {};
  List<Song> _songs = []; String _baseUrl = '';
  Timer? _sleepTimer;
  DateTime? sleepUntil;
  int _lastPosMs = 0;
  static const _bridge = MethodChannel('neka/bridge');

  List<Song> get songs => List.unmodifiable(_songs);
  String get baseUrl => _baseUrl;
  Song? get currentSong => (player.currentIndex ?? 0) >= 0 && (player.currentIndex ?? 0) < _songs.length ? _songs[player.currentIndex ?? 0] : null;
  bool get shuffleEnabled => player.shuffleModeEnabled;
  AppRepeatMode get repeatMode => player.loopMode == LoopMode.one ? AppRepeatMode.one : player.loopMode == LoopMode.all ? AppRepeatMode.all : AppRepeatMode.off;

  NekaSedaAudioHandler() {
    player.playbackEventStream.listen((_) => _broadcast());
    player.currentIndexStream.listen((i) {
      if (i != null && i < _songs.length) { final s = _songs[i]; mediaItem.add(s.toMediaItem(_baseUrl)); StatsService.recordPlay(s.id, s.title, s.artist); _pushBridge(); _persist(); }
    });
    player.durationStream.listen((d) { final it = mediaItem.value; if (it != null && d != null && d > Duration.zero) mediaItem.add(it.copyWith(duration: d)); });
    player.positionStream.listen((p) {
      if (player.playing) { final delta = p.inMilliseconds - _lastPosMs; if (delta > 0 && delta < 2000 && currentSong != null) StatsService.addMs(currentSong!.id, delta); }
      _lastPosMs = p.inMilliseconds;
    });
    Timer.periodic(const Duration(seconds: 5), (_) { _persist(); StatsService.flush(); });
    player.errorStream.listen((_) { if (currentSong != null) { unavailable.add(currentSong!.id); NotificationCenter.push('آهنگ در دسترس نیست', currentSong!.title, 'error'); _broadcast(); } });
  }

  Future<bool> playSongs(List<Song> songs, int index, String baseUrl, {int startMs = 0}) async {
    if (songs.isEmpty) return false;
    _songs = List.of(songs); _baseUrl = baseUrl;
    queue.add(_songs.map((s) => s.toMediaItem(baseUrl)).toList());
    try {
      await player.setAudioSources(songs.map((s) {
        final local = CacheManager.instance.localPathIfCached(s.id);
        if (local != null) { CacheManager.instance.touch(s.id); return AudioSource.file(local, tag: s.toMediaItem(baseUrl)); }
        return AudioSource.uri(Uri.parse(s.absoluteAudioUrl(baseUrl)), tag: s.toMediaItem(baseUrl));
      }).toList(), initialIndex: index.clamp(0, songs.length - 1), initialPosition: Duration(milliseconds: startMs));
      unawaited(player.play()); _pushBridge(); _persist(); return true;
    } catch (_) { if (currentSong != null) unavailable.add(currentSong!.id); _broadcast(); return false; }
  }

  Future<bool> resume(List<Song> all) async {
    final r = PlaybackStore.load(); if (r == null) return false;
    final ids = (r['ids'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final q = ids.map((id) => all.firstWhere((s) => s.id == id, orElse: () => Song(id: '', title: '', artist: '', genre: '', audio: '', cover: '', durationMs: 0))).where((s) => s.id.isNotEmpty).toList();
    if (q.isEmpty) return false;
    return playSongs(q, (r['index'] as num?)?.toInt() ?? 0, _baseUrl, startMs: (r['pos'] as num?)?.toInt() ?? 0);
  }

  void _persist() { if (_songs.isEmpty) return; PlaybackStore.save(_songs.map((s) => s.id).toList(), player.currentIndex ?? 0, player.position.inMilliseconds); }
  void _pushBridge() { final s = currentSong; _bridge.invokeMethod('setState', {'title': s?.title ?? '', 'artist': s?.artist ?? '', 'playing': player.playing, 'cover': s?.absoluteCoverUrl(_baseUrl) ?? ''}).catchError((_) {}); }

  void _broadcast() {
    playbackState.add(playbackState.value.copyWith(
      controls: [MediaControl.skipToPrevious, if (player.playing) MediaControl.pause else MediaControl.play, MediaControl.skipToNext, MediaControl.stop],
      systemActions: const {MediaAction.seek, MediaAction.seekForward, MediaAction.seekBackward, MediaAction.setSpeed},
      androidCompactActionIndices: const [0, 1, 2],
      processingState: const {ProcessingState.idle: AudioProcessingState.idle, ProcessingState.loading: AudioProcessingState.loading, ProcessingState.buffering: AudioProcessingState.buffering, ProcessingState.ready: AudioProcessingState.ready, ProcessingState.completed: AudioProcessingState.completed}[player.processingState]!,
      playing: player.playing, updatePosition: player.position, bufferedPosition: player.bufferedPosition, speed: player.speed, queueIndex: player.currentIndex ?? 0,
      repeatMode: repeatMode == AppRepeatMode.off ? AudioServiceRepeatMode.none : repeatMode == AppRepeatMode.one ? AudioServiceRepeatMode.one : AudioServiceRepeatMode.all,
      shuffleMode: shuffleEnabled ? AudioServiceShuffleMode.all : AudioServiceShuffleMode.none,
    ));
    _pushBridge();
  }

  @override Future<void> play() async { await player.play(); _pushBridge(); }
  @override Future<void> pause() async { await player.pause(); _pushBridge(); _persist(); }
  @override Future<void> seek(Duration position) => player.seek(position);
  @override Future<void> setSpeed(double speed) => player.setSpeed(speed);
  @override Future<void> skipToNext() => player.seekToNext();
  @override Future<void> skipToPrevious() => player.seekToPrevious();
  @override Future<void> skipToQueueItem(int index) => player.seek(Duration.zero, index: index);
  @override Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async { await player.setLoopMode(repeatMode == AudioServiceRepeatMode.one ? LoopMode.one : repeatMode == AudioServiceRepeatMode.none ? LoopMode.off : LoopMode.all); _broadcast(); }
  @override Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async { await player.setShuffleModeEnabled(shuffleMode != AudioServiceShuffleMode.none); _broadcast(); }
  Future<void> cycleRepeat() async { await player.setLoopMode(repeatMode == AppRepeatMode.off ? LoopMode.all : repeatMode == AppRepeatMode.all ? LoopMode.one : LoopMode.off); _broadcast(); }
  Future<void> toggleShuffle() async { await player.setShuffleModeEnabled(!shuffleEnabled); _broadcast(); }
  Future<void> reorderQueue(int oldI, int newI) async { if (newI > oldI) newI--; final s = _songs.removeAt(oldI); _songs.insert(newI, s); await player.moveAudioSource(oldI, newI); queue.add(_songs.map((e) => e.toMediaItem(_baseUrl)).toList()); _persist(); }
  Future<void> removeFromQueue(int i) async { _songs.removeAt(i); await player.removeAudioSourceAt(i); queue.add(_songs.map((e) => e.toMediaItem(_baseUrl)).toList()); _persist(); }

  void setSleepTimer(int minutes) {
    _sleepTimer?.cancel(); sleepUntil = DateTime.now().add(Duration(minutes: minutes));
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (t) async {
      final left = sleepUntil!.difference(DateTime.now()).inSeconds;
      if (left <= 10 && left > 0) { await player.setVolume(left / 10); }
      if (left <= 0) { t.cancel(); await player.pause(); await player.setVolume(1); sleepUntil = null; NotificationCenter.push('تایمر خواب', 'پخش متوقف شد', 'sleep'); _broadcast(); }
    });
    _broadcast();
  }
  void cancelSleepTimer() { _sleepTimer?.cancel(); sleepUntil = null; player.setVolume(1); _broadcast(); }

  @override Future<void> stop() async { await player.stop(); await super.stop(); }
  @override Future<void> onTaskRemoved() async { _persist(); await stop(); }
}