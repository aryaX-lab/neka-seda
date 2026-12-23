import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'hive_init.dart';
class Notify extends ChangeNotifier {
  Notify._(); static final instance=Notify._();
  static const _ch=MethodChannel('neka/notify');
  List<Map> list(){ final l=<Map>[]; for(final k in HiveInit.notifications.keys){ l.add(Map<String,dynamic>.from(HiveInit.notifications.get(k) as Map)); } l.sort((a,b)=>(b['ts'] as int).compareTo(a['ts'] as int)); return l; }
  int get unread=>list().where((m)=>m['read']!=true).length;
  void add(String title,String body,String type){
    final id=DateTime.now().millisecondsSinceEpoch.toString();
    HiveInit.notifications.put(id,{'id':id,'title':title,'body':body,'type':type,'ts':DateTime.now().millisecondsSinceEpoch,'read':false});
    notifyListeners();
    try{ _ch.invokeMethod('post',{'title':title,'body':body}); }catch(e){ /* optional */ }
  }
  void markAllRead(){ for(final k in HiveInit.notifications.keys.toList()){ final m=Map<String,dynamic>.from(HiveInit.notifications.get(k) as Map); m['read']=true; HiveInit.notifications.put(k,m); } notifyListeners(); }
  void remove(String id){ HiveInit.notifications.delete(id); notifyListeners(); }
  void clear(){ HiveInit.notifications.clear(); notifyListeners(); }
}