import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
    final s = Theme.of(context).colorScheme;
    final week = StatsService.lastDays(7);
    final maxMs = week.fold<int>(1, (m, e) => e.value > m ? e.value : m);
    final streak = StatsService.streak();

    // سبک‌ها از روی آهنگ‌های پخش‌شده
    final genreMs = <String, int>{};
    for (final m in StatsService.top(by: 1)) {
      final id = m['id'] as String;
      final song = catalog.allSongs.where((x) => x.id == id).firstOrNull;
      final g = song?.genre ?? 'سایر';
      genreMs[g] = (genreMs[g] ?? 0) + ((m['ms'] as num?)?.toInt() ?? 0);
    }
    final genreColors = [AppTheme.gold, AppTheme.teal, const Color(0xFF2E9E8F), const Color(0xFFD96C4F), const Color(0xFF7FB069), const Color(0xFFB57EDC)];

    final days = StatsService.days();
    final now = DateTime.now();
    final filtered = days.where((m) {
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
        appBar: AppBar(title: const Text('آمار من')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          // کارت امروز + استریک
          Row(children: [
            Expanded(child: _statCard('امروز', Formatters.duration(StatsService.todayMs()), '${StatsService.todayPlays()} پخش', AppTheme.teal)),
            const SizedBox(width: 12),
            Expanded(child: _statCard('استریک', '$streak', 'روز پشت‌سرهم', AppTheme.gold)),
          ]),
          const SizedBox(height: 16),
          // نمودار میله‌ای هفته
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: s.surfaceContainerHighest.withValues(alpha: .5)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('۷ روز اخیر', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              SizedBox(height: 160, child: BarChart(BarChartData(
                maxY: maxMs.toDouble(),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28,
                    getTitlesWidget: (v, m) {
                      final i = v.toInt();
                      if (i < 0 || i >= week.length) return const SizedBox();
                      return Padding(padding: const EdgeInsets.only(top: 6), child: Text('${i + 1}', style: const TextStyle(fontSize: 10)));
                    })),
                ),
                barGroups: [
                  for (var i = 0; i < week.length; i++)
                    BarChartGroupData(x: i, barRods: [
                      BarChartRodData(toY: week[i].value.toDouble(), width: 14, borderRadius: BorderRadius.circular(6),
                        gradient: const LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [AppTheme.teal, AppTheme.gold])),
                    ]),
                ],
              ))),
            ]),
          ),
          const SizedBox(height: 16),
          // نمودار دایره‌ای سبک‌ها
          if (genreMs.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: s.surfaceContainerHighest.withValues(alpha: .5)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('سبک‌های گوش‌داده', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                SizedBox(height: 180, child: PieChart(PieChartData(
                  sectionsSpace: 2, centerSpaceRadius: 42,
                  sections: [
                    for (var i = 0; i < genreMs.entries.length; i++)
                      PieChartSectionData(value: genreMs.entries.elementAt(i).value.toDouble(),
                        color: genreColors[i % genreColors.length], radius: 50, title: ''),
                  ],
                ))),
                const SizedBox(height: 12),
                Wrap(spacing: 12, runSpacing: 6, children: [
                  for (var i = 0; i < genreMs.entries.length; i++)
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: genreColors[i % genreColors.length])),
                      const SizedBox(width: 6),
                      Text(genreMs.entries.elementAt(i).key, style: const TextStyle(fontSize: 12)),
                    ]),
                ]),
              ]),
            ),
          const SizedBox(height: 16),
          // تاریخچه قابل فیلتر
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
            const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('داده‌ای در این بازه نیست.')))
          else
            ...filtered.map((m) => ListTile(
              leading: const Icon(Icons.calendar_today_rounded, color: AppTheme.gold),
              title: Text(m['day'] as String),
              subtitle: Text('${(m['plays'] as num?)?.toInt() ?? 0} پخش'),
              trailing: Text(Formatters.duration((m['ms'] as num?)?.toInt() ?? 0)),
            )),
        ]),
      ),
    );
  }

  Widget _statCard(String t, String v, String sub, Color c) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.withValues(alpha: .3), c.withValues(alpha: .1)]),
          border: Border.all(color: c.withValues(alpha: .4))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 12)),
          const SizedBox(height: 6),
          Text(v, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ]));
}