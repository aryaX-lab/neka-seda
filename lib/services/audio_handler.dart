import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song.dart';
import 'cache_manager.dart';

enum AppRepeatMode { off, all, one }

class NekaSedaAudioHandler extends BaseAudioHandler {
  final AudioPlayer player = AudioPlayer();
  final Set<String> unavailable = <String>{};

  List<Song> _original = [];
  List<Song> _songs = [];
  String _baseUrl = '';
  int _index = 0;
  bool _shuffle = false;
  AppRepeatMode _repeat = AppRepeatMode.off;

  bool get shuffleEnabled => _shuffle;
  AppRepeatMode get repeatMode => _repeat;
  String get baseUrl => _baseUrl;
  List<Song> get songs => List.unmodifiable(_songs);
  Song? get currentSong =>
      (_index >= 0 && _index < _songs.length) ? _songs[_index] : null;

  NekaSedaAudioHandler() {
    player.playbackEventStream.listen((_) => _broadcastState());
    player.durationStream.listen((d) {
      final item = mediaItem.value;
      if (item != null && d != null && d > Duration.zero) {
        mediaItem.add(item.copyWith(duration: d));
      }
    });
    player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        if (_repeat == AppRepeatMode.one) {
          unawaited(player.seek(Duration.zero));
          unawaited(player.play());
        } else {
          unawaited(skipToNext());
        }
      }
    });
  }

  Future<bool> playSongs(List<Song> songs, int startIndex, String baseUrl) async {
    if (songs.isEmpty) return false;
    _original = List.of(songs);
    _baseUrl = baseUrl;
    final safeIndex = startIndex.clamp(0, songs.length - 1);
    if (_shuffle) {
      final first = songs[safeIndex];
      final rest = List<Song>.of(songs)..removeAt(safeIndex);
      rest.shuffle();
      _songs = [first, ...rest];
      _index = 0;
    } else {
      _songs = List.of(songs);
      _index = safeIndex;
    }
    queue.add(_songs.map((s) => s.toMediaItem(_baseUrl)).toList());
    return _loadCurrent();
  }

  Future<bool> _loadCurrent() async {
    final song = currentSong;
    if (song == null) return false;
    mediaItem.add(song.toMediaItem(_baseUrl));
    try {
      final local = CacheManager.instance.localPathIfCached(song.id);
      if (local != null) {
        CacheManager.instance.touch(song.id);
        await player.setFilePath(local);
      } else {
        await player.setUrl(song.absoluteAudioUrl(_baseUrl));
        CacheManager.instance.downloadInBackground(song, _baseUrl);
      }
      unavailable.remove(song.id);
      _broadcastState();
      unawaited(player.play());
      return true;
    } catch (_) {
      unavailable.add(song.id);
      _broadcastState();
      return false;
    }
  }

  void _broadcastState() {
    playbackState.add(playbackState.value.copyWith(
      controls: [
        MediaControl.skipToPrevious,
        if (player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
        MediaControl.stop,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[player.processingState]!,
      playing: player.playing,
      updatePosition: player.position,
      bufferedPosition: player.bufferedPosition,
      speed: player.speed,
      queueIndex: _index,
      repeatMode: _repeat == AppRepeatMode.off
          ? AudioServiceRepeatMode.none
          : _repeat == AppRepeatMode.one
              ? AudioServiceRepeatMode.one
              : AudioServiceRepeatMode.all,
      shuffleMode:
          _shuffle ? AudioServiceShuffleMode.all : AudioServiceShuffleMode.none,
    ));
  }

  @override
  Future<void> play() => player.play();

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> setSpeed(double speed) => player.setSpeed(speed);

  @override
  Future<void> skipToNext() async {
    if (_songs.isEmpty) return;
    if (_index < _songs.length - 1) {
      _index++;
      await _loadCurrent();
    } else if (_repeat == AppRepeatMode.all || _shuffle) {
      _index = 0;
      await _loadCurrent();
    } else {
      await player.pause();
      await player.seek(Duration.zero);
      _broadcastState();
    }
  }

  @override
  Future<void> skipToPrevious() async {
    if (_songs.isEmpty) return;
    if (player.position > const Duration(seconds: 3)) {
      await player.seek(Duration.zero);
      return;
    }
    if (_index > 0) {
      _index--;
    } else if (_repeat == AppRepeatMode.all || _shuffle) {
      _index = _songs.length - 1;
    } else {
      await player.seek(Duration.zero);
      return;
    }
    await _loadCurrent();
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= _songs.length) return;
    _index = index;
    await _loadCurrent();
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    if (repeatMode == AudioServiceRepeatMode.none) {
      _repeat = AppRepeatMode.off;
    } else if (repeatMode == AudioServiceRepeatMode.one) {
      _repeat = AppRepeatMode.one;
    } else {
      _repeat = AppRepeatMode.all;
    }
    _broadcastState();
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    final enable = shuffleMode != AudioServiceShuffleMode.none;
    if (enable != _shuffle) {
      await toggleShuffle();
    }
  }

  Future<void> cycleRepeat() async {
    if (_repeat == AppRepeatMode.off) {
      _repeat = AppRepeatMode.all;
    } else if (_repeat == AppRepeatMode.all) {
      _repeat = AppRepeatMode.one;
    } else {
      _repeat = AppRepeatMode.off;
    }
    _broadcastState();
  }

  Future<void> toggleShuffle() async {
    final current = currentSong;
    _shuffle = !_shuffle;
    if (_original.isNotEmpty && current != null) {
      if (_shuffle) {
        final rest = List<Song>.of(_original)
          ..removeWhere((s) => s.id == current.id);
        rest.shuffle();
        _songs = [current, ...rest];
        _index = 0;
      } else {
        _songs = List.of(_original);
        final i = _songs.indexWhere((s) => s.id == current.id);
        _index = i < 0 ? 0 : i;
      }
      queue.add(_songs.map((s) => s.toMediaItem(_baseUrl)).toList());
    }
    _broadcastState();
  }

  @override
  Future<void> stop() async {
    await player.stop();
    await super.stop();
  }

  @override
  Future<void> onTaskRemoved() async {
    await stop();
  }
}