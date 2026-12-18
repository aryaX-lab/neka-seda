import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song.dart';
import '../utils/constants.dart';

class NekaSedaAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  final AudioPlayer _player = AudioPlayer();
  final List<Song> _playlist = [];
  String _baseUrl = AppConstants.defaultBaseUrl;
  int _currentIndex = 0;

  AudioPlayer get player => _player;
  String get baseUrl => _baseUrl;
  List<Song> get playlist => List.unmodifiable(_playlist);
  int get currentIndex => _currentIndex;

  NekaSedaAudioHandler() {
    _player.playbackEventStream.listen(_broadcastState);
    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        skipToNext();
      }
    });
  }

  void setBaseUrl(String url) {
    _baseUrl = url;
  }

  Future<void> loadPlaylist(List<Song> songs, int initialIndex, String baseUrl) async {
    _playlist.clear();
    _playlist.addAll(songs);
    _baseUrl = baseUrl;
    _currentIndex = initialIndex.clamp(0, songs.length - 1);
    await _loadCurrentSong();
  }

  Future<void> _loadCurrentSong() async {
    if (_playlist.isEmpty) return;
    final song = _playlist[_currentIndex];
    final mediaItem = song.toMediaItem(_baseUrl);
    
    queue.add(mediaItem);
    mediaItemSubject.add(mediaItem);
    
    try {
      await _player.setUrl(song.absoluteAudioUrl(_baseUrl));
    } catch (e) {
      print('Error loading audio: $e');
    }
  }

  void _broadcastState(PlaybackEvent event) {
    final playing = _player.playing;
    playbackState.add(playbackState.value.copyWith(
      controls: [
        MediaControl.skipToPrevious,
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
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
      }[_player.processingState]!,
      playing: playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: _currentIndex,
    ));
  }

  @override
  Future<void> play() => _player.play();
  
  @override
  Future<void> pause() => _player.pause();
  
  @override
  Future<void> seek(Duration position) => _player.seek(position);
  
  @override
  Future<void> skipToNext() async {
    if (_playlist.isEmpty) return;
    _currentIndex = (_currentIndex + 1) % _playlist.length;
    await _loadCurrentSong();
    play();
  }

  @override
  Future<void> skipToPrevious() async {
    if (_playlist.isEmpty) return;
    _currentIndex = (_currentIndex - 1 + _playlist.length) % _playlist.length;
    await _loadCurrentSong();
    play();
  }

  Future<void> setShuffle(bool shuffle) async {
    await _player.setShuffleModeEnabled(shuffle);
  }

  Future<void> setLoopMode(LoopMode mode) async {
    await _player.setLoopMode(mode);
  }

  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }
}
