import 'hive_init.dart';
class Notify {
  static void add(String title,String body,String type){ HiveInit.notifications.put(DateTime.now().millisecondsSinceEpoch.toString(),{'title':title,'body':body,'type':type,'ts':DateTime.now().millisecondsSinceEpoch}); }
  static List<Map> list(){ final l=<Map>[]; for(final k in HiveInit.notifications.keys){ l.add(Map<String,dynamic>.from(HiveInit.notifications.get(k) as Map)); } l.sort((a,b)=>(b['ts'] as int).compareTo(a['ts'] as int)); return l; }
  static void clear()=>HiveInit.notifications.clear();
}