import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/stats_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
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
    final days = List.generate(7, (i) {
      final d = DateTime.now().subtract(Duration(days: 6 - i));
      return MapEntry(d.toIso8601String().substring(0, 10), daily[d.toIso8601String().substring(0, 10)] ?? 0);
    });
    return Scaffold(
      appBar: AppBar(title: const Text('آمار من')),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 170), children: [
        Row(children: [
          Expanded(child: _card('امروز', FaNum.duration(Duration(milliseconds: todayMs)), AppTheme.teal)),
          const SizedBox(width: 12),
          Expanded(child: _card('استریک', '${FaNum.count(StatsService.instance.streak())} روز', AppTheme.amberVivid)),
        ]),
        const SizedBox(height: 16),
        _panel('${FaNum.count(7)} روز اخیر', SizedBox(height: 180, child: BarChart(BarChartData(
          barGroups: days.asMap().entries.map((e) => BarChartGroupData(
            x: e.key,
            barRods: [BarChartRodData(toY: (e.value.value / 60000).toDouble(), color: AppTheme.amberVivid, width: 14, borderRadius: BorderRadius.circular(6))],
          )).toList(),
          titlesData: FlTitlesData(show: false),
        )))),
        const SizedBox(height: 16),
        _panel('سبک‌های گوش‌داده', genres.isEmpty
            ? const EmptyState(icon: Icons.pie_chart_rounded, text: 'با پخش آهنگ پر می‌شود')
            : SizedBox(height: 180, child: PieChart(PieChartData(sections: genres.entries.toList().asMap().entries.map((e) => PieChartSectionData(
                value: e.value.value.toDouble(),
                color: AppTheme.chart[e.key % AppTheme.chart.length],
                radius: 50,
                title: genreFa(e.value.key),
              )).toList())))),
        const SizedBox(height: 16),
        _panel('برترین‌ها', top.isEmpty
            ? const EmptyState(icon: Icons.music_note_rounded, text: 'آهنگ پخش کن تا آمار پر شود')
            : Column(children: top.take(5).map((m) => ListTile(
                title: Text(m['title'] as String),
                subtitle: Text(m['artist'] as String),
                trailing: Text(FaNum.count((m['plays'] as num).toInt())),
              )).toList())),
      ]),
    );
  }
  Widget _card(String t, String v, Color c) => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: c.withValues(alpha: .2), border: Border.all(color: c.withValues(alpha: .5))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: TextStyle(color: c, fontSize: 12)), const SizedBox(height: 6), Text(v, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900))]));
  Widget _panel(String t, Widget child) => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: AppTheme.card), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 12), child]));
}