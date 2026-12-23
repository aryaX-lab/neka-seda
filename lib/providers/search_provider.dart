import 'package:flutter/foundation.dart';
import '../services/hive_init.dart';
class SearchProvider extends ChangeNotifier {
  List<String> history=[];
  SearchProvider(){ history=List<String>.from((HiveInit.history.get('q')??[]) as List); }
  void push(String q){ final t=q.trim(); if(t.isEmpty){return;} history.remove(t); history.insert(0,t); if(history.length>5){history=history.sublist(0,5);} HiveInit.history.put('q',history); notifyListeners(); }
  void clear(){ history.clear(); HiveInit.history.put('q',[]); notifyListeners(); }
}