import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_service/audio_service.dart';
import '../models/song.dart';
import '../services/audio_handler.dart';
import '../services/library_provider.dart';

class PlayerProvider extends ChangeNotifier {
  NekaSedaAudioHandler? _handler;
  List<Song> _playlist = [];
  LibraryProvider? _library;

  NekaSedaAudioHandler? get handler => _handler;
  List<Song> get playlist => _playlist;
  
  bool get isPlaying => _handler?.playbackState.value?.playing ?? false;
  Duration get position => _handler?.playbackState.value?.updatePosition ?? Duration.zero;
  Duration get duration {
    final mediaItem = _handler?.mediaItem.value;
    return mediaItem?.duration ?? Duration.zero;
  }
  Song? get currentSong {
    final idx = _handler?.playbackState.value?.queueIndex ?? 0;
    if (idx >= 0 && idx < _playlist.length) return _playlist[idx];
    return null;
  }
  bool get shuffle => _handler?._player.shuffleModeEnabled ?? false;
  LoopMode get repeatMode => _handler?._player.loopMode ?? LoopMode.off;
  double get speed => _handler?._player.speed ?? 1.0;

  Future<void> init(NekaSedaAudioHandler handler, LibraryProvider lib, String baseUrl) async {
    _handler = handler;
    _library = lib;
    _handler?.setBaseUrl(baseUrl);
    _handler?.playbackState.listen((_) => notifyListeners());
    _handler?.mediaItem.listen((_) => notifyListeners());
  }

  Future<void> playList(List<Song> songs, int initialIndex, String baseUrl) async {
    _playlist = songs;
    await _handler?.loadPlaylist(songs, initialIndex, baseUrl);
    if (_library != null && songs.isNotEmpty) {
      _library!.addToHistory(songs[initialIndex].id);
    }
    notifyListeners();
  }

  Future<void> playPause() async {
    if (isPlaying) {
      await _handler?.pause();
    } else {
      await _handler?.play();
    }
  }

  Future<void> next() => _handler?.skipToNext() ?? Future.value();
  Future<void> previous() => _handler?.skipToPrevious() ?? Future.value();
  
  Future<void> seek(Duration pos) => _handler?.seek(pos) ?? Future.value();

  Future<void> toggleShuffle() async {
    await _handler?.setShuffle(!shuffle);
    notifyListeners();
  }

  Future<void> cycleRepeat() async {
    LoopMode next;
    if (repeatMode == LoopMode.off) next = LoopMode.all;
    else if (repeatMode == LoopMode.all) next = LoopMode.one;
    else next = LoopMode.off;
    await _handler?.setRepeatMode(next);
    notifyListeners();
  }

  Future<void> setSpeed(double s) async {
    await _handler?.setSpeed(s);
    notifyListeners();
  }
}