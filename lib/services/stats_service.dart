import 'package:flutter/foundation.dart';
import '../models/song.dart';
import 'hive_init.dart';

class StatsService extends ChangeNotifier {
  StatsService._();
  static final instance = StatsService._();

  void recordPlay(Song s) {
    final ov = HiveInit.overrides.get(s.id);
    final durMs = ov is int ? ov : s.durationMs;
    final m = Map<String, dynamic>.from((HiveInit.stats.get(s.id) ?? {}) as Map);
    m['id'] = s.id; m['title'] = s.title; m['artist'] = s.artist; m['genre'] = s.genre;
    m['plays'] = ((m['plays'] ?? 0) as num).toInt() + 1;
    m['ms'] = ((m['ms'] ?? 0) as num).toInt() + durMs;
    m['last'] = DateTime.now().millisecondsSinceEpoch;
    HiveInit.stats.put(s.id, m);
    final day = DateTime.now().toIso8601String().substring(0, 10);
    final dm = Map<String, dynamic>.from((HiveInit.stats.get('day:$day') ?? {}) as Map);
    dm['plays'] = ((dm['plays'] ?? 0) as num).toInt() + 1;
    dm['ms'] = ((dm['ms'] ?? 0) as num).toInt() + durMs;
    HiveInit.stats.put('day:$day', dm);
    notifyListeners();
  }
  List<Map> top() { final l = <Map>[]; for (final k in HiveInit.stats.keys) { if (k.toString().startsWith('day:')) { continue; } final m = HiveInit.stats.get(k); if (m is Map) { l.add(m); } } l.sort((a, b) => ((b['plays'] ?? 0) as num).compareTo((a['plays'] ?? 0) as num)); return l; }
  Map<String, int> daily() { final m = <String, int>{}; for (final k in HiveInit.stats.keys) { if (k.toString().startsWith('day:')) { m[k.toString().substring(4)] = ((HiveInit.stats.get(k) as Map)['ms'] ?? 0) as int; } } return m; }
  Map<String, int> genreStats() { final m = <String, int>{}; for (final e in top()) { final g = (e['genre'] ?? '') as String; if (g.isEmpty) { continue; } m[g] = (m[g] ?? 0) + ((e['plays'] ?? 0) as num).toInt(); } return m; }
  int totalMs() { int t = 0; for (final e in top()) { t += ((e['ms'] ?? 0) as num).toInt(); } return t; }
  int totalPlays() { int t = 0; for (final e in top()) { t += ((e['plays'] ?? 0) as num).toInt(); } return t; }
  int streak() { int s = 0; var d = DateTime.now(); while (true) { final k = 'day:${d.toIso8601String().substring(0, 10)}'; if (HiveInit.stats.get(k) != null) { s++; d = d.subtract(const Duration(days: 1)); } else { break; } } return s; }
}