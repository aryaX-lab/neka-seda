import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/song.dart';
import 'hive_init.dart';
import 'notifications.dart';
class CacheManager extends ChangeNotifier {
  CacheManager._(); static final instance=CacheManager._();
  final Dio _dio=Dio();
  int get capMb=>(HiveInit.settings.get('cacheCapMb',defaultValue:500) as num).toInt();
  Future<Directory> _dir() async{ final d=await getApplicationSupportDirectory(); final c=Directory('${d.path}/cache'); if(!await c.exists()){await c.create(recursive:true);} return c; }
  String statusOf(String id){ final m=HiveInit.cache.get(id); return m==null?'none':(m as Map)['state'] as String; }
  String? pathOf(String id){ final m=HiveInit.cache.get(id); if(m is Map&&m['state']=='cached'){return m['path'] as String?;} return null; }
  int totalSize(){ int t=0; for(final k in HiveInit.cache.keys){ final m=HiveInit.cache.get(k); if(m is Map){t+=((m['size']??0) as num).toInt();} } return t; }
  Future<void> _evict(int need) async{
    final entries=<MapEntry>[]; for(final k in HiveInit.cache.keys){ final m=HiveInit.cache.get(k); if(m is Map&&m['state']=='cached'){entries.add(MapEntry(k.toString(),m));} }
    entries.sort((a,b)=>((a.value['ts']??0) as num).compareTo((b.value['ts']??0) as num));
    var freed=0;
    for(final e in entries){ if(totalSize()+need<=capMb*1048576){break;} final p=e.value['path']; if(p!=null){ final f=File(p as String); if(await f.exists()){await f.delete();} } await HiveInit.cache.delete(e.key); freed++; }
    if(freed>0){notifyListeners();}
  }
  Future<bool> download(Song s,String base) async{
    try{
      Notify.instance.add('در حال دانلود','${s.title} در حال دانلود است…','info');
      HiveInit.cache.put(s.id,{'state':'downloading'}); notifyListeners();
      final d=await _dir(); final f=File('${d.path}/${s.id}.mp3');
      await _dio.download(s.absoluteAudioUrl(base),f.path);
      final size=await f.length();
      await _evict(size);
      HiveInit.cache.put(s.id,{'state':'cached','path':f.path,'size':size,'ts':DateTime.now().millisecondsSinceEpoch});
      Notify.instance.add('دانلود کامل شد','${s.title} برای پخش آفلاین آماده است.','success');
      notifyListeners(); return true;
    }catch(e){ HiveInit.cache.put(s.id,{'state':'error'}); Notify.instance.add('خطای دانلود','دانلود ${s.title} ناموفق بود.','error'); notifyListeners(); return false; }
  }
  Future<void> deleteSong(String id) async{ final m=HiveInit.cache.get(id); if(m!=null){ final p=(m as Map)['path']; if(p!=null){ final f=File(p as String); if(await f.exists()){await f.delete();} } } await HiveInit.cache.delete(id); notifyListeners(); }
  Future<void> clear() async{ for(final k in HiveInit.cache.keys.toList()){ await deleteSong(k as String); } notifyListeners(); }
}