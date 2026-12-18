import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/core.dart';
import '../services/core.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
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
          title: const Text('دانلودها'),
          actions: [
            if (items.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.delete_sweep),
                onPressed: () async {
                  await CacheManager.instance.clearAll();
                  if (mounted) setState(() {});
                },
              ),
          ],
        ),
        body: items.isEmpty
            ? const Center(child: Text('هنوز آهنگی دانلود نشده است.'))
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (c, i) {
                  final m = items[i];
                  final mb = ((m['size'] as num?)?.toInt() ?? 0) / (1024 * 1024);
                  return ListTile(
                    leading: const Icon(Icons.offline_pin, color: Colors.greenAccent),
                    title: Text((m['title'] as String?) ?? m['id'].toString()),
                    subtitle: Text(
                      '${(m['artist'] as String?) ?? ''} \u2022 ${mb.toStringAsFixed(1)} مگابایت',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        await CacheManager.instance.deleteSong(m['id'] as String);
                        if (mounted) setState(() {});
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final totalMin = StatsService.totalMs() / 60000;
    final topPlay = StatsService.top(by: 0).take(8).toList();
    final topTime = StatsService.top(by: 1).take(8).toList();
    final s = Theme.of(context).colorScheme;

    return AppShell(
      index: 4,
      child: Scaffold(
        appBar: AppBar(title: const Text('آمار من')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: AppTheme.hero(s),
            ),
            child: Column(children: [
              const Text('دقایق گوش‌داده', style: TextStyle(color: Colors.white70)),
              Text(
                totalMin.toStringAsFixed(0),
                style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.w900),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('بیشترین پخش', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ...topPlay.map((m) => ListTile(
                leading: const BrandIcon('note', color: AppTheme.gold),
                title: Text((m['title'] as String?) ?? ''),
                subtitle: Text('${(m['plays'] as num?)?.toInt() ?? 0} پخش'),
              )),
          const SizedBox(height: 20),
          const Text('بیشترین زمان', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ...topTime.map((m) => ListTile(
                leading: const BrandIcon('wave', color: AppTheme.electric),
                title: Text((m['title'] as String?) ?? ''),
                subtitle: Text(Formatters.duration((m['ms'] as num?)?.toInt() ?? 0)),
              )),
        ]),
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
        title: const Text('مرکز اعلان‌ها'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () {
              NotificationCenter.clear();
              setState(() {});
            },
          ),
        ],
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
                if (type == 'download') {
                  icon = Icons.download_done;
                  color = Colors.greenAccent;
                } else if (type == 'error') {
                  icon = Icons.error_outline;
                  color = Colors.redAccent;
                } else if (type == 'sleep') {
                  icon = Icons.bedtime;
                  color = Colors.amber;
                } else {
                  icon = Icons.notifications;
                  color = Colors.amber;
                }
                return ListTile(
                  leading: Icon(icon, color: color),
                  title: Text((m['title'] as String?) ?? ''),
                  subtitle: Text((m['body'] as String?) ?? ''),
                );
              },
            ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _export(BuildContext context) async {
    final lib = context.read<LibraryProvider>();
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/neka-playlists.json');
    await f.writeAsString(lib.exportPlaylists());
    await Share.shareXFiles([XFile(f.path)], text: 'پلی‌لیست‌های نکا صدا');
  }

  Future<void> _import(BuildContext context) async {
    final lib = context.read<LibraryProvider>();
    final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (r == null || r.files.single.path == null) return;
    lib.importPlaylists(await File(r.files.single.path!).readAsString());
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('پلی‌لیست‌ها وارد شدند.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<SettingsProvider>();
    final catalog = context.read<CatalogProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات')),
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
        const Text('ظاهر', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'dark', label: Text('تاریک'), icon: Icon(Icons.dark_mode)),
            ButtonSegment(value: 'light', label: Text('روشن'), icon: Icon(Icons.light_mode)),
            ButtonSegment(value: 'system', label: Text('سیستم'), icon: Icon(Icons.settings_brightness)),
          ],
          selected: {st.themeModeName},
          onSelectionChanged: (x) => st.set('themeMode', x.first),
        ),
        SwitchListTile(
          title: const Text('مشکی خالص (AMOLED)'),
          value: st.isAmoled,
          onChanged: (v) => st.set('amoled', v),
        ),
        SwitchListTile(
          title: const Text('رنگ Material You از والپیپر'),
          value: st.dynamicColor,
          onChanged: (v) => st.set('dynamicColor', v),
        ),
        SwitchListTile(
          title: const Text('ویژوالایزر'),
          value: st.visualizer,
          onChanged: (v) => st.set('visualizer', v),
        ),
        SwitchListTile(
          title: const Text('دانلود خودکار علاقه‌مندی‌ها'),
          value: st.autoCacheFav,
          onChanged: (v) => st.set('autoCacheFav', v),
        ),
        const Divider(height: 32),
        const Text('حافظه پنهان', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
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
          decoration: const InputDecoration(
            labelText: 'حداکثر حجم حافظه پنهان',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: 200, child: Text('200 مگابایت')),
            DropdownMenuItem(value: 500, child: Text('500 مگابایت')),
            DropdownMenuItem(value: 1000, child: Text('1000 مگابایت')),
            DropdownMenuItem(value: 2000, child: Text('2000 مگابایت')),
          ],
          onChanged: (v) {
            if (v != null) st.set('cacheLimitMb', v);
          },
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
          icon: const Icon(Icons.delete_outline),
          label: const Text('پاک کردن حافظه پنهان'),
        ),
        const Divider(height: 32),
        ListTile(
          leading: const Icon(Icons.ios_share),
          title: const Text('خروجی پلی‌لیست‌ها'),
          onTap: () => _export(context),
        ),
        ListTile(
          leading: const Icon(Icons.file_download),
          title: const Text('وارد کردن پلی‌لیست‌ها'),
          onTap: () => _import(context),
        ),
        ListTile(
          leading: const Icon(Icons.directions_car_rounded),
          title: const Text('حالت رانندگی'),
          onTap: () => Navigator.pushNamed(context, '/driving'),
        ),
        ListTile(
          leading: const Icon(Icons.info_rounded),
          title: const Text('درباره نکا صدا'),
          subtitle: const Text('سازنده: Melika \u2022 نسخه 1.2.0'),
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
    final s = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('درباره نکا صدا')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Center(
          child: Column(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset('assets/icon.png', width: 110, height: 110),
            ),
            const SizedBox(height: 14),
            const Text('نکا صدا', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text('نسخه 1.2.0', style: TextStyle(color: s.onSurfaceVariant)),
          ]),
        ),
        const SizedBox(height: 24),
        _card(context, 'سازنده', 'Melika', Icons.person_rounded),
        _card(context, 'سازگاری', 'از اندروید ۵ (API 21) تا اندروید ۱۶ (API 36)', Icons.android_rounded),
        _card(
          context,
          'معماری',
          'بدون سرور مرکزی؛ فهرست از فضای ابری، داده‌های کاربر فقط روی دستگاه',
          Icons.cloud_off_rounded,
        ),
        const SizedBox(height: 16),
        const Text('امکانات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        _f('پخش پس‌زمینه، لاک‌اسکرین و Android Auto', Icons.notifications_active_rounded),
        _f('ویجت خانه و کاشی تنظیمات سریع', Icons.widgets_rounded),
        _f('صف واقعی با گذار بدون برش', Icons.queue_music_rounded),
        _f('دانلود آفلاین + مدیر دانلود', Icons.download_for_offline_rounded),
        _f('تایمر خواب با شمارش معکوس و فید', Icons.bedtime_rounded),
        _f('آمار شخصی و مرکز اعلان‌ها', Icons.insights_rounded),
        _f('Material You + ویژوالایزر زنده', Icons.palette_rounded),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'ساخته‌شده با Flutter و عشق به موسیقی مازنی',
            style: TextStyle(color: s.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ),
      ]),
    );
  }

  Widget _f(String t, IconData i) => ListTile(leading: Icon(i, color: AppTheme.gold), title: Text(t));

  Widget _card(BuildContext context, String title, String body, IconData icon) {
    final s = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: s.surfaceContainerHighest.withValues(alpha: .5),
      ),
      child: Row(children: [
        Icon(icon, color: s.primary, size: 30),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(body, style: TextStyle(color: s.onSurfaceVariant)),
          ]),
        ),
      ]),
    );
  }
}