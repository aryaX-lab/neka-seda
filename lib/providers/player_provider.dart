import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song.dart';
import '../services/audio_handler.dart';
import '../services/stats_service.dart';
import '../services/hive_init.dart';
import 'settings_provider.dart';

enum AppRepeatMode { off, all, one }

class PlayerProvider extends ChangeNotifier {
  final NekaAudioHandler handler;
  final SettingsProvider settings;
  final ValueNotifier<int> sessionIdNotifier = ValueNotifier<int>(0);
  Timer? _sleepTimer;
  DateTime? sleepUntil;
  Timer? _tick;

  PlayerProvider(this.handler, this.settings) {
    handler.playbackState.listen((_) { notifyListeners(); _updateWidget(); });
    handler.player.positionStream.listen((_) { notifyListeners(); });
    handler.player.durationStream.listen((d) {
      if (d != null && currentSong != null) {
        HiveInit.overrides.put(currentSong!.id, d.inMilliseconds);
      }
      sessionIdNotifier.value = handler.sessionId;
      notifyListeners();
    });
  }

  List<Song> get queue => handler.songs;
  Song? get currentSong => queue.isEmpty ? null : queue[handler.index.clamp(0, queue.length - 1)];
  bool get isPlaying => handler.playbackState.value.playing;
  bool get isBuffering { final s = handler.playbackState.value.processingState; return s == AudioProcessingState.buffering || s == AudioProcessingState.loading; }
  Duration get position => handler.player.position;
  Duration get duration => handler.player.duration ?? Duration(milliseconds: currentSong?.durationMs ?? 0);
  int durationMsOf(Song s) { final o = HiveInit.overrides.get(s.id); return o is int ? o : s.durationMs; }
  bool get shuffle => handler.player.shuffleModeEnabled;
  double get speed => handler.player.speed;
  int get sessionId => handler.sessionId;
  AppRepeatMode get repeatMode { final l = handler.player.loopMode; return l == LoopMode.one ? AppRepeatMode.one : (l == LoopMode.all ? AppRepeatMode.all : AppRepeatMode.off); }

  void playSongs(List<Song> s, int i, String base) {
    handler.setQueue(s, i, base);
    if (currentSong != null) { StatsService.instance.recordPlay(currentSong!); }
    _applyAutoEq();
    notifyListeners();
    _updateWidget();
  }
  void playAt(int i) { handler.playAt(i); if (currentSong != null) { StatsService.instance.recordPlay(currentSong!); } notifyListeners(); }
  void addToQueue(Song s) { handler.addToQueue(s); notifyListeners(); }
  void next() { handler.next(); if (currentSong != null) { StatsService.instance.recordPlay(currentSong!); } notifyListeners(); }
  void previous() { handler.previous(); if (currentSong != null) { StatsService.instance.recordPlay(currentSong!); } notifyListeners(); }
  void playPause() { isPlaying ? handler.pause() : handler.play(); notifyListeners(); }
  void seek(Duration d) => handler.seek(d);
  void toggleShuffle() => handler.setShuffleMode(shuffle ? AudioServiceShuffleMode.none : AudioServiceShuffleMode.all);
  void cycleRepeat() { final m = repeatMode == AppRepeatMode.off ? AudioServiceRepeatMode.all : (repeatMode == AppRepeatMode.all ? AudioServiceRepeatMode.one : AudioServiceRepeatMode.none); handler.setRepeatMode(m); notifyListeners(); }
  void setRepeat(AppRepeatMode m) { handler.setRepeatMode(m == AppRepeatMode.one ? AudioServiceRepeatMode.one : (m == AppRepeatMode.all ? AudioServiceRepeatMode.all : AudioServiceRepeatMode.none)); notifyListeners(); }
  void setSpeed(double s) => handler.setSpeed(s);
  void reorder(int o, int n) { final q = List<Song>.from(queue); final item = q.removeAt(o); q.insert(n.clamp(0, q.length), item); handler.setQueue(q, handler.index, ''); notifyListeners(); }
  void removeAt(int i) { final q = List<Song>.from(queue); q.removeAt(i); handler.setQueue(q, 0, ''); notifyListeners(); }
  void setSleep(int min) { _sleepTimer?.cancel(); _tick?.cancel(); sleepUntil = DateTime.now().add(Duration(minutes: min)); _tick = Timer.periodic(const Duration(seconds: 1), (_) { notifyListeners(); }); _sleepTimer = Timer(Duration(minutes: min), () { handler.pause(); sleepUntil = null; _tick?.cancel(); notifyListeners(); }); notifyListeners(); }
  void cancelSleep() { _sleepTimer?.cancel(); _tick?.cancel(); sleepUntil = null; notifyListeners(); }
  Duration? get sleepLeft => sleepUntil?.difference(DateTime.now());

  void _applyAutoEq() {
    if (!settings.autoEq || currentSong == null) { return; }
    const presets = {'shotti':[5,4,3,2,0,-2,2,3,4,4],'jaddei':[0,2,4,5,6,5,4,2,0,-2],'hamasi':[4,3,2,1,0,0,1,2,3,4],'takdast':[2,1,0,1,2,2,1,0,1,2],'remix':[6,5,3,1,0,-1,1,3,5,6],'aramesh':[-2,-1,0,1,2,1,0,-1,-2,-3]};
    final p = presets[currentSong!.genre] ?? presets['jaddei']!;
    settings.setEqBands(List<double>.from(p));
    _sendEq();
  }
  void _sendEq() { const ch = MethodChannel('neka/eq'); ch.invokeMethod('init', {'sessionId': sessionId}); ch.invokeMethod('setBands', {'bands': settings.eqBands}); ch.invokeMethod('setEnabled', {'enabled': true}); }
  Future<void> _updateWidget() async { try { final s = currentSong; await HomeWidget.saveWidgetData<String>('title', s?.title ?? 'نکا صدا'); await HomeWidget.saveWidgetData<String>('artist', s?.artist ?? ''); await HomeWidget.saveWidgetData<bool>('isPlaying', isPlaying); await HomeWidget.updateWidget(androidName: 'NekaWidget'); } catch (e) { /* widget optional */ } }

  @override
  void dispose() {
    sessionIdNotifier.dispose();
    _sleepTimer?.cancel();
    _tick?.cancel();
    super.dispose();
  }
}