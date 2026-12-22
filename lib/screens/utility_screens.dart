// lib/screens/utility_screens.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/core.dart';
import '../services/core.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/ui.dart';

class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});
  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  @override
  Widget build(BuildContext context) {
    final items = CacheManager.instance.cached();
    return AppShell(
      index: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('دانلودها', style: TextStyle(fontFamily: 'Lalezar', fontSize: 24, color: AppTheme.gold)),
          actions: [
            if (items.isNotEmpty)
              IconButton(icon: const Icon(Icons.delete_sweep_rounded), onPressed: () async { await CacheManager.instance.clearAll(); if (mounted) setState(() {}); }),
          ],
        ),
          body: items.isEmpty
            ? const Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.download_done_rounded, size: 54, color: AppTheme.gold),
                  SizedBox(height: 12),
                  Text('هنوز آهنگی دانلود نشده است.'),
                ]),
              )
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (c, i) {
                  final m = items[i];
                  final mb = ((m['size'] as num?)?.toInt() ?? 0) / (1024 * 1024);
                  return ListTile(
                    leading: const Icon(Icons.offline_pin_rounded, color: AppTheme.success),
                    title: Text((m['title'] as String?) ?? m['id'].toString()),
                    subtitle: Text('${(m['artist'] as String?) ?? ''} • ${mb.toStringAsFixed(1)} مگابایت'),
                    trailing: IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () async { await CacheManager.instance.deleteSong(m['id'] as String); if (mounted) setState(() {}); }),
                  );
                }),
      ),
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    NotificationCenter.markAll();
  }

  @override
  Widget build(BuildContext context) {
    final items = NotificationCenter.all();
    return Scaffold(
      appBar: AppBar(
        title: Text('مرکز اعلان‌ها', style: TextStyle(fontFamily: 'Lalezar', fontSize: 23, color: AppTheme.gold)),
        actions: [IconButton(icon: const Icon(Icons.delete_sweep_rounded), onPressed: () { NotificationCenter.clear(); setState(() {}); })],
      ),
      body: items.isEmpty
          ? const Center(child: Text('اعلانی نیست.'))
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (c, i) {
                final m = items[i];
                final type = m['type'] as String?;
                IconData icon;
                Color color;
                if (type == 'download') { icon = Icons.download_done_rounded; color = AppTheme.success; }
                else if (type == 'error') { icon = Icons.error_outline_rounded; color = AppTheme.danger; }
                else if (type == 'sleep') { icon = Icons.bedtime_rounded; color = AppTheme.gold; }
                else { icon = Icons.notifications_rounded; color = AppTheme.info; }
                return ListTile(leading: Icon(icon, color: color), title: Text((m['title'] as String?) ?? ''), subtitle: Text((m['body'] as String?) ?? ''));
              }),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final st = context.watch<SettingsProvider>();
    final catalog = context.read<CatalogProvider>();

    return Scaffold(
      appBar: AppBar(title: Text('تنظیمات', style: TextStyle(fontFamily: 'Lalezar', fontSize: 24, color: AppTheme.gold))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ListTile(
          leading: const Icon(Icons.refresh_rounded),
          title: const Text('به‌روزرسانی فهرست'),
          subtitle: const Text('دریافت جدیدترین آهنگ‌ها از سرور'),
          onTap: () async {
            final m = ScaffoldMessenger.of(context);
            await catalog.loadEverything(force: true);
            if (!mounted) return;
            m.showSnackBar(const SnackBar(content: Text('فهرست به‌روزرسانی شد.')));
          },
        ),
        const Divider(height: 32),
        const Text('ظاهر', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.gold)),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'dark', label: Text('تاریک'), icon: Icon(Icons.dark_mode_rounded)),
            ButtonSegment(value: 'light', label: Text('روشن'), icon: Icon(Icons.light_mode_rounded)),
            ButtonSegment(value: 'system', label: Text('سیستم'), icon: Icon(Icons.settings_brightness_rounded)),
          ],
          selected: {st.themeModeName},
          onSelectionChanged: (x) => st.set('themeMode', x.first),
        ),
        SwitchListTile(title: const Text('مشکی خالص (AMOLED)'), value: st.isAmoled, onChanged: (v) => st.set('amoled', v)),
        SwitchListTile(title: const Text('ویژوالایزر'), value: st.visualizer, onChanged: (v) => st.set('visualizer', v)),
        SwitchListTile(title: const Text('دانلود خودکار علاقه‌مندی‌ها'), value: st.autoCacheFav, onChanged: (v) => st.set('autoCacheFav', v)),
        const Divider(height: 32),
        const Text('حافظه پنهان', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.gold)),
        FutureBuilder<int>(
          future: CacheManager.instance.totalBytes(),
          builder: (c, snap) {
            final mb = ((snap.data ?? 0) / (1024 * 1024)).toStringAsFixed(1);
            return Text('حجم استفاده‌شده: $mb مگابایت');
          },
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          initialValue: st.cacheLimitMb,
          decoration: const InputDecoration(labelText: 'حداکثر حجم حافظه پنهان'),
          items: const [
            DropdownMenuItem(value: 200, child: Text('200 مگابایت')),
            DropdownMenuItem(value: 500, child: Text('500 مگابایت')),
            DropdownMenuItem(value: 1000, child: Text('1000 مگابایت')),
            DropdownMenuItem(value: 2000, child: Text('2000 مگابایت')),
          ],
          onChanged: (v) { if (v != null) st.set('cacheLimitMb', v); },
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () async {
            final m = ScaffoldMessenger.of(context);
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('پاک کردن حافظه پنهان؟'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('انصراف')),
                  FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('پاک کن')),
                ],
              ),
            );
            if (ok == true) {
              await CacheManager.instance.clearAll();
              if (!mounted) return;
              setState(() {});
              m.showSnackBar(const SnackBar(content: Text('حافظه پنهان پاک شد.')));
            }
          },
          icon: const Icon(Icons.delete_outline_rounded), label: const Text('پاک کردن حافظه پنهان'),
        ),
        const Divider(height: 32),
        ListTile(leading: const Icon(Icons.directions_car_rounded), title: const Text('حالت رانندگی'), onTap: () => Navigator.pushNamed(context, '/driving')),
        ListTile(
          leading: const Icon(Icons.info_rounded),
          title: const Text('درباره نکا صدا'),
          subtitle: Text('سازنده: ${AppConstants.developer} • نسخه ${AppConstants.appVersion}'),
          onTap: () => Navigator.pushNamed(context, '/about'),
        ),
      ]),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('درباره نکا صدا', style: TextStyle(fontFamily: 'Lalezar', fontSize: 23, color: AppTheme.gold))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Center(child: Column(children: [
          ClipRRect(borderRadius: BorderRadius.circular(28), child: Image.asset('assets/icon.png', width: 112, height: 112)),
          const SizedBox(height: 14),
          Text('نکا صدا', style: TextStyle(fontFamily: 'Lalezar', fontSize: 34, color: AppTheme.gold)),
          const SizedBox(height: 4),
          Text('نسخه ${AppConstants.appVersion}', style: const TextStyle(fontSize: 14, color: AppTheme.cream)),
        ])),
        const SizedBox(height: 22),
        _card('سازنده', AppConstants.developer, Icons.person_rounded),
        _card('سازگاری', 'اندروید ۵ تا ۱۷ (API 21–37)', Icons.android_rounded),
        _card('معماری', 'بدون سرور مرکزی — داده‌ها فقط روی دستگاه', Icons.cloud_off_rounded),
        _card('حریم خصوصی', 'بدون اشتراک‌گذاری آهنگ؛ پخش فقط داخل اپ', Icons.lock_rounded),
        const SizedBox(height: 18),
        Text('تغییرات نسخه ${AppConstants.appVersion}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.gold)),
        const SizedBox(height: 8),
                _item('رابط کاربری نسل ۲۰۲۷ با پالت اختصاصی نکا'),
        _item('اسپلش ویدیویی پایدار (تبدیل خودکار در CI)'),
        _item('بازگردانی ساخت پلی‌لیست + گرید واکنش‌گرا'),
        _item('اصلاح ترتیب زمان پخش و کنتراست آمار'),
        _item('مهاجرت به Built-in Kotlin'),
        _item('بهینه‌سازی حجم، رم و مصرف پردازنده'),
        const SizedBox(height: 18),
        const Center(child: Text('ساخته‌شده با ❤️ برای موسیقی مازنی', textAlign: TextAlign.center)),
      ]),
    );
  }

  Widget _item(String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.check_circle_rounded, color: AppTheme.gold, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(t)),
        ]));

  Widget _card(String title, String body, IconData icon) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: AppTheme.card, border: Border.all(color: AppTheme.teal.withValues(alpha: .3))),
        child: Row(children: [
          Icon(icon, color: AppTheme.gold, size: 28),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.gold)),
            const SizedBox(height: 4),
            Text(body),
          ])),
        ]));
}