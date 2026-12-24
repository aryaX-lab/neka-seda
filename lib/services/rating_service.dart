import '../services/hive_init.dart';

class RatingService {
  static void rate(String songId, int stars, {String comment = ''}) {
    final box = HiveInit.stats;
    final key = 'rating:$songId';
    box.put(key, {'songId': songId, 'stars': stars, 'comment': comment, 'ts': DateTime.now().millisecondsSinceEpoch});
  }
  static Map? getRating(String songId) {
    final box = HiveInit.stats;
    final key = 'rating:$songId';
    final m = box.get(key);
    return m is Map ? Map<String, dynamic>.from(m) : null;
  }
  static List<Map> getAllRatings() {
    final box = HiveInit.stats;
    final l = <Map>[];
    for (final k in box.keys) {
      if (k.toString().startsWith('rating:')) {
        final m = box.get(k);
        if (m is Map) l.add(Map<String, dynamic>.from(m));
      }
    }
    l.sort((a, b) => (b['ts'] as int).compareTo(a['ts'] as int));
    return l;
  }
}