import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/settings_provider.dart';
import '../services/cache_manager.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override State<SettingsScreen> createState() => _SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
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
          selected: {settings.themeModeName},
          onSelectionChanged: (x) => settings.setThemeModeName(x.first),
        ),
        SwitchListTile(title: const Text('مشکی خالص (AMOLED)'), value: settings.isAmoled, onChanged: settings.setAmoled),
        const Divider(height: 32),
        const Text('حافظه پنهان', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        FutureBuilder<int>(future: CacheManager.instance.totalBytes(), builder: (c, snap) {
          final mb = ((snap.data ?? 0) / (1024 * 1024)).toStringAsFixed(1);
          return Text('حجم استفاده‌شده: $mb مگابایت');
        }),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          // ignore: deprecated_member_use
          value: settings.cacheLimitMb,
          decoration: const InputDecoration(labelText: 'حداکثر حجم حافظه پنهان', border: OutlineInputBorder()),
          items: const [
            DropdownMenuItem(value: 200, child: Text('200 مگابایت')),
            DropdownMenuItem(value: 500, child: Text('500 مگابایت')),
            DropdownMenuItem(value: 1000, child: Text('1000 مگابایت')),
            DropdownMenuItem(value: 2000, child: Text('2000 مگابایت')),
          ],
          onChanged: (v) { if (v != null) settings.setCacheLimitMb(v); },
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () async {
            final m = ScaffoldMessenger.of(context);
            final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
              title: const Text('پاک کردن حافظه پنهان؟'),
              actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('انصراف')),
                        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('پاک کن'))]));
            if (ok == true) { await CacheManager.instance.clearAll(); if (!mounted) return; setState(() {});
              m.showSnackBar(const SnackBar(content: Text('حافظه پنهان پاک شد.'))); }
          },
          icon: const Icon(Icons.delete_outline), label: const Text('پاک کردن حافظه پنهان'),
        ),
        const Divider(height: 32),
        ListTile(leading: const Icon(Icons.directions_car_rounded), title: const Text('حالت رانندگی'),
          onTap: () => Navigator.pushNamed(context, '/driving')),
        ListTile(leading: const Icon(Icons.info_rounded), title: const Text('درباره نکا صدا'),
          subtitle: const Text('سازنده: Melika • نسخه 1.1.0'),
          onTap: () => Navigator.pushNamed(context, '/about')),
      ]),
    );
  }
}