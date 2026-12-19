// lib/screens/stats_screen.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/song.dart';
import '../providers/core.dart';
import '../services/core.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ui.dart';

class StatsProScreen extends StatefulWidget {
  const StatsProScreen({super.key});
  @override
  State<StatsProScreen> createState() => _StatsProScreenState();
}

class _StatsProScreenState extends State<StatsProScreen> {
  String _range = 'week';

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final week = StatsService.lastDays(7);
    final maxMs = week.fold<int>(1, (m, e) => e.value > m ? e.value : m);
    final hasWeek = week.any((e) => e.value > 0);
    final streak = StatsService.streak();

    final genreMs = <String, int>{};
    for (final m in StatsService.top(by: 1)) {
      final id = m['id'] as String;
      Song? song;
      for (final x in catalog.allSongs) { if (x.id == id) { song = x; break; } }
      final g = song?.genre ?? 'سایر';
      genreMs[g] = (genreMs[g] ?? 0) + ((m['ms'] as num?)?.toInt() ?? 0);
    }
    final genreEntries = genreMs.entries.where((e) => e.value > 0).toList();

    final now = DateTime.now();
    final filtered = StatsService.days().where((m) {
      final d = DateTime.tryParse(m['day'] as String);
      if (d == null) return false;
      final diff = now.difference(d).inDays;
      if (_range == 'today') return diff == 0;
      if (_range == 'week') return diff < 7;
      if (_range == 'month') return diff < 30;
      return true;
    }).toList();

    return AppShell(
      index: 4,
      child: Scaffold(
        appBar: AppBar(title: Text('آمار من', style: GoogleFonts.lalezar(fontSize: 25, color: AppTheme.gold))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Row(children: [
            Expanded(child: _statCard('امروز', Formatters.duration(StatsService.todayMs()), '${StatsService.todayPlays()} پخش', AppTheme.teal)),
            const SizedBox(width: 12),
            Expanded(child: _statCard('استریک', '$streak', 'روز پشت‌سرهم', AppTheme.gold)),
          ]),
          const SizedBox(height: 14),
          _panel('۷ روز اخیر', SizedBox(
            height: 170,
            child: hasWeek
                ? BarChart(BarChartData(
                    maxY: maxMs.toDouble(),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 26,
                        getTitlesWidget: (v, m) {
                          final i = v.toInt();
                          if (i < 0 || i >= week.length) return const SizedBox();
                          return Padding(padding: const EdgeInsets.only(top: 6), child: Text(week[i].key.substring(8), style: const TextStyle(fontSize: 10, color: AppTheme.cream)));
                        })),
                    ),
                    barGroups: [
                      for (var i = 0; i < week.length; i++)
                        BarChartGroupData(x: i, barRods: [
                          BarChartRodData(toY: week[i].value.toDouble(), width: 15, borderRadius: BorderRadius.circular(7),
                            gradient: const LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [AppTheme.teal, AppTheme.gold])),
                        ]),
                    ],
                  ))
                : const _ChartEmpty(text: 'هنوز گوش نداده‌ای'),
          )),
          const SizedBox(height: 14),
          _panel('سبک‌های گوش‌داده', SizedBox(
            height: 200,
            child: genreEntries.isEmpty
                ? const _ChartEmpty(text: 'با پخش آهنگ، این نمودار پر می‌شود')
                : Row(children: [
                    Expanded(child: PieChart(PieChartData(sectionsSpace: 3, centerSpaceRadius: 38,
                      sections: [
                        for (var i = 0; i < genreEntries.length; i++)
                          PieChartSectionData(value: genreEntries[i].value.toDouble(), color: AppTheme.chart[i % AppTheme.chart.length], radius: 48, title: ''),
                      ]))),
                    const SizedBox(width: 12),
                    Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < genreEntries.length && i < 8; i++)
                          Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.chart[i % AppTheme.chart.length])),
                            const SizedBox(width: 6),
                            Text(genreEntries[i].key, style: const TextStyle(fontSize: 12)),
                          ])),
                      ]),
                  ]),
          )),
          const SizedBox(height: 14),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'today', label: Text('امروز')),
              ButtonSegment(value: 'week', label: Text('هفته')),
              ButtonSegment(value: 'month', label: Text('ماه')),
              ButtonSegment(value: 'all', label: Text('همه')),
            ],
            selected: {_range},
            onSelectionChanged: (x) => setState(() => _range = x.first),
          ),
          const SizedBox(height: 8),
          if (filtered.isEmpty)
            const Padding(padding: EdgeInsets.all(26), child: Center(child: Text('داده‌ای در این بازه نیست.')))
          else
            ...filtered.map((m) => ListTile(
                  leading: const Icon(Icons.calendar_today_rounded),
                  title: Text(m['day'] as String),
                  subtitle: Text('${(m['plays'] as num?)?.toInt() ?? 0} پخش'),
                  trailing: Text(Formatters.duration((m['ms'] as num?)?.toInt() ?? 0), style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.w800)),
                )),
        ]),
      ),
    );
  }

  Widget _panel(String title, Widget child) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: AppTheme.card, border: Border.all(color: AppTheme.teal.withValues(alpha: .25))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 14),
          child,
        ]));

  Widget _statCard(String t, String v, String sub, Color c) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.withValues(alpha: .45), c.withValues(alpha: .15)]),
          border: Border.all(color: c.withValues(alpha: .55)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: TextStyle(color: Color.lerp(c, Colors.white, .65), fontWeight: FontWeight.w800, fontSize: 13)),
          const SizedBox(height: 6),
          Text(v, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 11.5, color: Colors.white70)),
        ]));
}

class _ChartEmpty extends StatelessWidget {
  final String text;
  const _ChartEmpty({required this.text});
  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.insights_rounded, size: 34, color: AppTheme.gold.withValues(alpha: .5)),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(color: AppTheme.cream, fontSize: 13)),
        ]),
      );
}