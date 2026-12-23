import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song.dart';
import 'cache_manager.dart';
class NekaAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer player=AudioPlayer();
  List<Song> _queue=[]; int _index=0; String _base='';
  List<Song> get songs=>_queue; int get index=>_index;
  int get sessionId=>player.androidAudioSessionId??0;
  NekaAudioHandler(){
    player.playerStateStream.listen((s){
      playbackState.add(playbackState.value.copyWith(
        processingState:{ProcessingState.idle:AudioProcessingState.idle,ProcessingState.loading:AudioProcessingState.loading,ProcessingState.buffering:AudioProcessingState.buffering,ProcessingState.ready:AudioProcessingState.ready,ProcessingState.completed:AudioProcessingState.completed}[s.processingState]!,
        playing:s.playing,updatePosition:player.position,bufferedPosition:player.bufferedPosition,speed:player.speed,
        controls:[MediaControl.skipToPrevious,s.playing?MediaControl.pause:MediaControl.play,MediaControl.skipToNext],systemActions:{MediaAction.seek}));
    });
    player.durationStream.listen((d){ final i=mediaItem.value; if(i!=null){mediaItem.add(i.copyWith(duration:d));} });
    player.processingStateStream.listen((s){ if(s==ProcessingState.completed){next();} });
  }
  void setQueue(List<Song> q,int i,String base){ _queue=q;_index=i;_base=base;
    queue.add(q.map((s)=>MediaItem(id:s.id,title:s.title,artist:s.artist,artUri:Uri.tryParse(s.absoluteCoverUrl(base)),duration:Duration(milliseconds:s.durationMs))).toList());
    _playCurrent(); }
  Future<void> _playCurrent() async{ if(_queue.isEmpty){return;} final s=_queue[_index];
    mediaItem.add(MediaItem(id:s.id,title:s.title,artist:s.artist,artUri:Uri.tryParse(s.absoluteCoverUrl(_base)),duration:Duration(milliseconds:s.durationMs)));
    final cached=CacheManager.instance.pathOf(s.id);
    if(cached!=null){ await player.setFilePath(cached); } else { await player.setUrl(s.absoluteAudioUrl(_base)); }
    player.play(); }
  void playAt(int i){ _index=i.clamp(0,_queue.length-1); _playCurrent(); }
  void addToQueue(Song s){ _queue.add(s); queue.add([...queue.value,MediaItem(id:s.id,title:s.title,artist:s.artist)]); }
  @override Future<void> play()=>player.play();
  @override Future<void> pause()=>player.pause();
  @override Future<void> seek(Duration position)=>player.seek(position);
  @override Future<void> setSpeed(double speed)=>player.setSpeed(speed);
  @override Future<void> skipToNext()=>next();
  @override Future<void> skipToPrevious()=>previous();
  Future<void> next() async{ if(_queue.isEmpty){return;} _index=(_index+1)%_queue.length; await _playCurrent(); }
  Future<void> previous() async{ if(_queue.isEmpty){return;} _index=(_index-1+_queue.length)%_queue.length; await _playCurrent(); }
  @override Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async{ await player.setShuffleModeEnabled(shuffleMode==AudioServiceShuffleMode.all); playbackState.add(playbackState.value.copyWith(shuffleMode:shuffleMode)); }
  @override Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async{ await player.setLoopMode(repeatMode==AudioServiceRepeatMode.one?LoopMode.one:(repeatMode==AudioServiceRepeatMode.all?LoopMode.all:LoopMode.off)); playbackState.add(playbackState.value.copyWith(repeatMode:repeatMode)); }
  @override Future<void> stop() async{ await player.stop(); await super.stop(); }
}