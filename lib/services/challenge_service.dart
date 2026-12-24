import '../services/hive_init.dart';

class ChallengeService {
  static const challenges = [
    {'id': 'weekly5', 'title': '۵ آهنگ مازنی این هفته', 'target': 5, 'reward': 'مدال برنز'},
    {'id': 'daily1', 'title': '۱ آهنگ امروز', 'target': 1, 'reward': 'مدال طلایی'},
    {'id': 'genre3', 'title': '۳ سبک مختلف', 'target': 3, 'reward': 'مدال نقره'},
  ];
  
  static List<Map> getActiveChallenges() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final todayPlays = (HiveInit.stats.get('day:$today') as Map? ?? {})['plays'] ?? 0;
    return challenges.map((c) {
      final progress = (todayPlays as num).toInt();
      final completed = progress >= (c['target'] as num).toInt();
      return {...c, 'progress': progress, 'completed': completed};
    }).toList();
  }
}