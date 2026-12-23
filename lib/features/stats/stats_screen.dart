import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/stats_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/empty_state.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final top = StatsService.top();
    final daily = StatsService.daily();
    final genres = StatsService.genreStats();

    return Scaffold(
      appBar: AppBar(title: const Text('آمار من')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(child: _card('امروز', FaNum.duration(Duration(milliseconds: (daily[DateTime.now().toIso8601String().substring(0, 10)] ?? 0) * 0)), AppTheme.teal)),
              const SizedBox(width: 12),
              Expanded(child: _card('استریک', '${FaNum.count(StatsService.streak())} روز', AppTheme.amberVivid)),
            ],
          ),
          const SizedBox(height: 16),
          _panel(
            '۷ روز اخیر',
            daily.isEmpty
                ? const EmptyState(icon: Icons.insights_rounded, text: 'آهنگ پخش کن تا آمار پر شود')
                : SizedBox(
                    height: 180,
                    child: BarChart(
                      BarChartData(
                        barGroups: daily.entries.toList().asMap().entries.map((e) => BarChartGroupData(
                          x: e.key,
                          barRods: [BarChartRodData(toY: (e.value.value).toDouble(), color: AppTheme.amberVivid, width: 14, borderRadius: BorderRadius.circular(6))],
                        )).toList(),
                        titlesData: FlTitlesData(show: false),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          _panel(
            'سبک‌های گوش‌داده',
            genres.isEmpty
                ? const EmptyState(icon: Icons.pie_chart_rounded, text: 'با پخش آهنگ پر می‌شود')
                : SizedBox(
                    height: 180,
                    child: PieChart(
                      PieChartData(
                        sections: genres.entries.toList().asMap().entries.map((e) => PieChartSectionData(
                          value: e.value.value.toDouble(),
                          color: AppTheme.chart[e.key % AppTheme.chart.length],
                          radius: 50,
                          title: '',
                        )).toList(),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          _panel(
            'برترین‌ها',
            top.isEmpty
                ? const EmptyState(icon: Icons.music_note_rounded, text: 'داده‌ای نیست')
                : Column(
                    children: top.take(5).map((m) => ListTile(
                      title: Text(m['title'] as String),
                      subtitle: Text(m['artist'] as String),
                      trailing: Text(FaNum.count((m['plays'] as num).toInt())),
                    )).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _card(String t, String v, Color c) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: c.withValues(alpha: .2),
        border: Border.all(color: c.withValues(alpha: .5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t, style: TextStyle(color: c, fontSize: 12)),
          const SizedBox(height: 6),
          Text(v, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _panel(String t, Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: AppTheme.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}