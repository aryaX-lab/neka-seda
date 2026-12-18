import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('درباره نکا صدا')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Center(child: Column(children: [
          ClipRRect(borderRadius: BorderRadius.circular(28), child: Image.asset('assets/icon.png', width: 110, height: 110))
            .animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
          const SizedBox(height: 14),
          const Text('نکا صدا', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text('نسخه 1.1.0', style: TextStyle(color: s.onSurfaceVariant)),
        ])),
        const SizedBox(height: 24),
        _card(context, 'سازنده', 'Melika', Icons.person_rounded),
        _card(context, 'سازگاری', 'از اندروید ۵ (API 21) تا اندروید ۱۴+ (API 34)', Icons.android_rounded),
        _card(context, 'معماری', 'بدون سرور مرکزی؛ فهرست از فضای ابری، داده‌های کاربر فقط روی دستگاه', Icons.cloud_off_rounded),
        const SizedBox(height: 16),
        const Text('امکانات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        _feature('پخش پس‌زمینه و کنترل لاک‌اسکرین', Icons.notifications_active_rounded),
        _feature('دانلود آفلاین با مدیریت حافظه پنهان', Icons.download_for_offline_rounded),
        _feature('تایمر خواب و صف پخش', Icons.bedtime_rounded),
        _feature('حالت رانندگی با دکمه‌های بزرگ', Icons.directions_car_rounded),
        _feature('جستجوی هوشمند فارسی', Icons.search_rounded),
        _feature('تم تاریک، روشن و AMOLED', Icons.dark_mode_rounded),
        _feature('رنگ پویا از کاور آهنگ', Icons.palette_rounded),
        const SizedBox(height: 16),
        Center(child: Text('ساخته‌شده با Flutter و عشق به موسیقی مازنی',
          style: TextStyle(color: s.onSurfaceVariant), textAlign: TextAlign.center)),
      ]),
    );
  }

  Widget _feature(String t, IconData icon) => ListTile(
        leading: Icon(icon, color: AppTheme.gold),
        title: Text(t),
      ).animate().fadeIn(duration: 350.ms).slideX(begin: 0.05, end: 0);

  Widget _card(BuildContext context, String title, String body, IconData icon) {
    final s = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20),
        color: s.surfaceContainerHighest.withValues(alpha: 0.5)),
      child: Row(children: [
        Icon(icon, color: s.primary, size: 30), const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4), Text(body, style: TextStyle(color: s.onSurfaceVariant)),
        ])),
      ]));
  }
}