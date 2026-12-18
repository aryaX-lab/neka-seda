import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import '../models/song.dart';
import '../services/audio_handler.dart';
import 'library_provider.dart';

class PlayerProvider extends ChangeNotifier {
  NekaSedaAudioHandler? _handler;
  LibraryProvider? _library;
  String? _error;
  Timer? _sleepTimer;
  DateTime? sleepUntil;

  bool get ready => _handler != null;
  NekaSedaAudioHandler get handler => _handler!;

  void attach(NekaSedaAudioHandler h, LibraryProvider lib) {
    if (_handler != null) return;
    _handler = h; _library = lib;
    h.playbackState.listen((_) => notifyListeners());
    h.mediaItem.listen((_) => notifyListeners());
  }

  bool get isPlaying => _handler?.playbackState.value.playing ?? false;
  bool get isBuffering {
    final s = _handler?.playbackState.value.processingState;
    return s == AudioProcessingState.buffering || s == AudioProcessingState.loading;
  }
  Duration get position => _handler?.player.position ?? Duration.zero;
  Duration get duration => _handler?.player.duration ?? _handler?.mediaItem.value?.duration ?? Duration.zero;
  Song? get currentSong => _handler?.currentSong;
  List<Song> get queue => _handler?.songs ?? [];
  bool get shuffle => _handler?.shuffleEnabled ?? false;
  AppRepeatMode get repeatMode => _handler?.repeatMode ?? AppRepeatMode.off;
  double get speed => _handler?.player.speed ?? 1.0;
  bool isUnavailable(String id) => _handler?.unavailable.contains(id) ?? false;
  String? takeError() { final e = _error; _error = null; return e; }

  Future<void> playSongs(List<Song> songs, int index, String baseUrl) async {
    if (_handler == null || songs.isEmpty) return;
    final ok = await _handler!.playSongs(songs, index, baseUrl);
    if (ok) { _library?.addHistory(songs[index.clamp(0, songs.length - 1)]); _error = null; }
    else { _error = 'این آهنگ موقتاً در دسترس نیست.'; }
    notifyListeners();
  }

  Future<void> playAt(int i) async => _handler?.skipToQueueItem(i);
  Future<void> playPause() async {
    if (_handler == null) return;
    if (isPlaying) { await _handler!.pause(); } else { unawaited(_handler!.play()); }
  }
  Future<void> next() async => _handler?.skipToNext();
  Future<void> previous() async => _handler?.skipToPrevious();
  Future<void> seek(Duration p) async => _handler?.seek(p);
  Future<void> toggleShuffle() async { await _handler?.toggleShuffle(); notifyListeners(); }
  Future<void> cycleRepeat() async { await _handler?.cycleRepeat(); notifyListeners(); }
  Future<void> setSpeed(double s) async { await _handler?.setSpeed(s); notifyListeners(); }

  void setSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    sleepUntil = DateTime.now().add(Duration(minutes: minutes));
    _sleepTimer = Timer(Duration(minutes: minutes), () async {
      await _handler?.pause();
      sleepUntil = null;
      notifyListeners();
    });
    notifyListeners();
  }
  void cancelSleepTimer() { _sleepTimer?.cancel(); sleepUntil = null; notifyListeners(); }
}