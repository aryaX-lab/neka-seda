import '../models/song.dart';
import '../services/hive_init.dart';
import '../core/utils/formatters.dart';

class NekaAI {
  static String getTimeBasedMood() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'morning';
    if (hour >= 12 && hour < 17) return 'afternoon';
    if (hour >= 17 && hour < 21) return 'evening';
    return 'night';
  }
  static List<Song> suggestByTimeOfDay(List<Song> allSongs) {
    final mood = getTimeBasedMood();
    final moodGenres = {'morning': ['shotti', 'takdast'], 'afternoon': ['hamasi', 'remix'], 'evening': ['jaddei', 'shotti'], 'night': ['aramesh', 'jaddei']};
    final genres = moodGenres[mood] ?? ['shotti'];
    final result = allSongs.where((s) => genres.contains(s.genre)).toList();
    result.shuffle();
    return result;
  }
  static List<Song> suggestSimilar(Song current, List<Song> allSongs) {
    final result = allSongs.where((s) => s.genre == current.genre && s.id != current.id).toList();
    result.shuffle();
    return result;
  }
  static String generateInsight() {
    final stats = HiveInit.stats;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final todayPlays = stats.get('day:$today');
    if (todayPlays == null) return 'امروز هنوز آهنگی گوش ندادی!';
    final plays = (todayPlays as Map)['plays'] ?? 0;
    if ((plays as num) == 0) return 'امروز هنوز آهنگی گوش ندادی!';
    final genreStats = <String, int>{};
    for (final key in stats.keys) {
      if (key.toString().startsWith('day:')) continue;
      final m = stats.get(key);
      if (m is Map) {
        final g = (m['genre'] ?? '') as String;
        if (g.isNotEmpty) genreStats[g] = (genreStats[g] ?? 0) + ((m['plays'] ?? 0) as num).toInt();
      }
    }
    final p = FaNum.count(plays.toInt());
    if (genreStats.isEmpty) return 'امروز $p آهنگ گوش دادی!';
    final topGenre = genreStats.entries.reduce((a, b) => a.value > b.value ? a : b).key;
    final mood = topGenre == 'shotti' ? 'انرژی بالایی داری!' : topGenre == 'aramesh' ? 'به دنبال آرامشی!' : 'سلیقه خوبی داری!';
    return 'امروز $p آهنگ گوش دادی. بیشتر ${genreFa(topGenre)} گوش دادی. $mood';
  }
}