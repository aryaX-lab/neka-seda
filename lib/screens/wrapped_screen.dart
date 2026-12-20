// lib/screens/wrapped_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/core.dart';
import '../services/core.dart';
import '../theme/app_theme.dart';

class WrappedScreen extends StatelessWidget {
  const WrappedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final topSongs = StatsService.top(by: 1).take(5).toList();
    final totalPlays = StatsService.top().fold<int>(0, (sum, m) => sum + ((m['plays'] as num?)?.toInt() ?? 0));
    final totalMs = StatsService.totalMs();
    final totalHours = (totalMs / (1000 * 60 * 60)).toStringAsFixed(1);

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // هدر
            Center(
              child: Column(
                children: [
                  Text('آمار سال ۱۴۰۵', style: GoogleFonts.lalezar(fontSize: 36, color: AppTheme.amberVivid)),
                  const SizedBox(height: 8),
                  Text('گوش دادن تو به نکا صدا', style: TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // کارت‌های آمار
            _StatCard(title: 'کل پخش‌ها', value: '$totalPlays', icon: Icons.play_circle_rounded, color: AppTheme.amberVivid),
            const SizedBox(height: 16),
            _StatCard(title: 'ساعت گوش دادن', value: totalHours, icon: Icons.schedule_rounded, color: AppTheme.teal),
            const SizedBox(height: 16),
            _StatCard(title: 'آهنگ‌های منحصر به فرد', value: '${StatsService.top().length}', icon: Icons.music_note_rounded, color: AppTheme.lagoon),
            const SizedBox(height: 32),

            // برترین آهنگ‌ها
            Text('برترین آهنگ‌های تو', style: GoogleFonts.lalezar(fontSize: 24, color: AppTheme.amberVivid)),
            const SizedBox(height: 16),
            ...topSongs.asMap().entries.map((e) => _TopSongCard(index: e.key + 1, songMap: e.value, catalog: catalog)),
            const SizedBox(height: 32),

            // پیام پایانی
            Center(
              child: Column(
                children: [
                  Icon(Icons.celebration_rounded, size: 64, color: AppTheme.amberVivid),
                  const SizedBox(height: 16),
                  Text('ممنون که با نکا صدا گوش می‌دی!', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text('با نکا صدا، موسیقی مازنی همیشه تو جیبته 🎵', style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(colors: [color.withValues(alpha: .3), color.withValues(alpha: .1)]),
        border: Border.all(color: color.withValues(alpha: .5)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopSongCard extends StatelessWidget {
  final int index;
  final Map songMap;
  final CatalogProvider catalog;
  const _TopSongCard({required this.index, required this.songMap, required this.catalog});

  @override
  Widget build(BuildContext context) {
    final title = songMap['title'] as String? ?? 'ناشناس';
    final artist = songMap['artist'] as String? ?? '';
    final plays = (songMap['plays'] as num?)?.toInt() ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppTheme.card,
        border: Border.all(color: AppTheme.amberVivid.withValues(alpha: .3)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.amberVivid),
            child: Center(child: Text('$index', style: const TextStyle(color: AppTheme.tealDeep, fontWeight: FontWeight.w900))),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(artist, style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          Column(
            children: [
              Icon(Icons.play_arrow_rounded, color: AppTheme.amberVivid, size: 20),
              Text('$plays', style: TextStyle(color: AppTheme.amberVivid, fontSize: 12, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}