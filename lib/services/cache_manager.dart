import 'dart:io';
import 'package:dio/dio.dart'; import 'package:path_provider/path_provider.dart';
import '../models/song.dart'; import 'hive_init.dart';
class CacheManager {
  CacheManager._(); static final instance=CacheManager._();
  final Dio _dio=Dio();
  Future<Directory> _dir() async{ final d=await getApplicationSupportDirectory(); final c=Directory('${d.path}/cache'); if(!await c.exists()) await c.create(recursive:true); return c; }
  String statusOf(String id){ final m=HiveInit.cache.get(id); return m==null?'none':(m as Map)['state'] as String; }
  Future<bool> download(Song s,String base) async{
    try{
      HiveInit.cache.put(s.id,{'state':'downloading'});
      final d=await _dir(); final f=File('${d.path}/${s.id}.mp3');
      await _dio.download(s.absoluteAudioUrl(base),f.path);
      HiveInit.cache.put(s.id,{'state':'cached','path':f.path,'size':await f.length()});
      return true;
    }catch(e){ HiveInit.cache.put(s.id,{'state':'error'}); return false; }
  }
  Future<void> deleteSong(String id) async{ final m=HiveInit.cache.get(id); if(m!=null){ final p=(m as Map)['path']; if(p!=null){ final f=File(p as String); if(await f.exists()) await f.delete(); } } await HiveInit.cache.delete(id); }
  int totalSize(){ int t=0; for(final k in HiveInit.cache.keys){ final m=HiveInit.cache.get(k); if(m is Map) t+=((m['size']??0) as num).toInt(); } return t; }
  Future<void> clear() async{ for(final k in HiveInit.cache.keys.toList()){ await deleteSong(k as String); } }
}