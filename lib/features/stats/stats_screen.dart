import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/stats_service.dart';
import '../../services/ai_assistant.dart';
import '../../services/challenge_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/gradients.dart';
import '../../core/utils/formatters.dart';
import '../../core/icons/app_icons.dart';
import '../../widgets/empty_state.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<StatsService>();
    final top = StatsService.instance.top();
    final daily = StatsService.instance.daily();
    final genres = StatsService.instance.genreStats();
    final todayMs = daily[DateTime.now().toIso8601String().substring(0, 10)] ?? 0;
    final insight = NekaAI.generateInsight();
    final challenges = ChallengeService.getActiveChallenges();
    final days = List.generate(7, (i) {
      final d = DateTime.now().subtract(Duration(days: 6 - i));
      return MapEntry(d.toIso8601String().substring(0, 10), daily[d.toIso8601String().substring(0, 10)] ?? 0);
    });

    return Scaffold(
      appBar: AppBar(title: const Text('آمار من')),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 170), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: AppGradients.gold, boxShadow: [BoxShadow(color: AppTheme.amberVivid.withValues(alpha: .3), blurRadius: 16)]),
          child: Row(children: [const AppIcon('stats', size: 28, color: Colors.white), const SizedBox(width: 12), Expanded(child: Text(insight, style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white, height: 1.5)))]),
        ),
        const SizedBox(height: 16),
        const Text('چالش‌های این هفته', style: TextStyle(fontFamily: 'Lalezar', fontSize: 20, color: AppTheme.amberVivid)),
        const SizedBox(height: 8),
        ...challenges.map((ch) {
          final completed = ch['completed'] as bool;
          final progress = ch['progress'] as int;
          final target = ch['target'] as int;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: AppTheme.card, border: Border.all(color: completed ? AppTheme.success : Colors.white24)),
            child: Row(children: [
              AppIcon(completed ? 'check' : 'stats', size: 24, color: completed ? AppTheme.success : AppTheme.amberVivid),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(ch['title'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('پیشرفت: ${FaNum.count(progress)} / ${FaNum.count(target)}', style: const TextStyle(fontSize: 11, color: Colors.white70)),
              ])),
              if (completed) const Icon(Icons.check_circle, color: AppTheme.success, size: 24),
            ]),
          );
        }),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _card('امروز', FaNum.duration(Duration(milliseconds: todayMs)), AppTheme.teal)),
          const SizedBox(width: 12),
          Expanded(child: _card('استریک', '${FaNum.count(StatsService.instance.streak())} روز', AppTheme.amberVivid)),
        ]),
        const SizedBox(height: 16),
        _panel('${FaNum.count(7)} روز اخیر', days.every((e) => e.value == 0)
            ? const EmptyState(icon: Icons.insights_rounded, text: 'آهنگ پخش کن تا آمار پر شود')
            : SizedBox(height: 180, child: BarChart(BarChartData(barGroups: days.asMap().entries.map((e) => BarChartGroupData(x: e.key, barRods: [BarChartRodData(toY: (e.value.value / 60000).toDouble(), color: AppTheme.amberVivid, width: 14, borderRadius: BorderRadius.circular(6))])).toList(), titlesData: FlTitlesData(show: false))))),
        const SizedBox(height: 16),
        _panel('سبک‌های گوش‌داده', genres.isEmpty
            ? const EmptyState(icon: Icons.pie_chart_rounded, text: 'با پخش آهنگ پر می‌شود')
            : SizedBox(height: 180, child: PieChart(PieChartData(sections: genres.entries.toList().asMap().entries.map((e) => PieChartSectionData(value: e.value.value.toDouble(), color: AppTheme.chart[e.key % AppTheme.chart.length], radius: 50, title: genreFa(e.value.key))).toList())))),
        const SizedBox(height: 16),
        _panel('برترین‌ها', top.isEmpty
            ? const EmptyState(icon: Icons.music_note_rounded, text: 'آهنگ پخش کن تا آمار پر شود')
            : Column(children: top.take(5).map((m) => ListTile(title: Text(m['title'] as String), subtitle: Text(m['artist'] as String), trailing: Text(FaNum.count((m['plays'] as num).toInt())))).toList())),
      ]),
    );
  }

  Widget _card(String t, String v, Color c) => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: c.withValues(alpha: .2), border: Border.all(color: c.withValues(alpha: .5))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: TextStyle(color: c, fontSize: 12)), const SizedBox(height: 6), Text(v, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900))]));
  Widget _panel(String t, Widget child) => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: AppTheme.card), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 12), child]));
}