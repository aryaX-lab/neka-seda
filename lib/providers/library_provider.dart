import 'package:flutter/foundation.dart';
import '../models/song.dart'; import '../models/playlist.dart'; import '../services/hive_init.dart'; import '../services/cache_manager.dart';
class LibraryProvider extends ChangeNotifier {
  Set<String> favs={}; List<Playlist> playlists=[];
  LibraryProvider(){ favs=Set<String>.from(HiveInit.favorites.keys.map((e)=>e.toString()));
    playlists=HiveInit.playlists.values.map((e)=>Playlist.fromJson(Map<String,dynamic>.from(e as Map))).toList();
    if(!playlists.any((p)=>p.id=='road')){ final p=Playlist(id:'road',name:'جاده‌ای',songIds:[]); playlists.add(p); HiveInit.playlists.put('road',p.toJson()); } }
  bool isFavorite(String id)=>favs.contains(id);
  Future<void> toggleFavorite(Song s,{bool autoCache=false,String baseUrl=''}) async{
    if(favs.contains(s.id)){ favs.remove(s.id); await HiveInit.favorites.delete(s.id); }
    else{ favs.add(s.id); await HiveInit.favorites.put(s.id,true); if(autoCache){CacheManager.instance.download(s,baseUrl);} }
    notifyListeners(); }
  String createPlaylist(String name){ final id=DateTime.now().millisecondsSinceEpoch.toString(); final p=Playlist(id:id,name:name,songIds:[]); playlists.add(p); HiveInit.playlists.put(id,p.toJson()); notifyListeners(); return id; }
  void deletePlaylist(String pid){ playlists.removeWhere((e)=>e.id==pid); HiveInit.playlists.delete(pid); notifyListeners(); }
  void addToPlaylist(String pid,Song s){ final p=playlists.firstWhere((e)=>e.id==pid); if(!p.songIds.contains(s.id)){ p.songIds.add(s.id); HiveInit.playlists.put(pid,p.toJson()); notifyListeners(); } }
  void removeFromPlaylist(String pid,String sid){ final p=playlists.firstWhere((e)=>e.id==pid); p.songIds.remove(sid); HiveInit.playlists.put(pid,p.toJson()); notifyListeners(); }
  Playlist? byId(String id){ try{return playlists.firstWhere((e)=>e.id==id);}catch(e){return null;} }
}