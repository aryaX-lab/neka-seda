import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/settings_provider.dart';
import '../services/cache_manager.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _urlController =
        TextEditingController(text: context.read<SettingsProvider>().baseUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final catalog = context.read<CatalogProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('منبع آهنگ‌ها',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _urlController,
            keyboardType: TextInputType.url,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(
              labelText: 'آدرس baseUrl',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              FilledButton(
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await settings.setBaseUrl(_urlController.text);
                  await catalog.loadEverything(force: true);
                  if (!mounted) return;
                  messenger.showSnackBar(
                      const SnackBar(content: Text('ذخیره شد.')));
                },
                child: const Text('ذخیره و به‌روزرسانی'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () async {
                  _urlController.text = AppConstants.defaultBaseUrl;
                  await settings.setBaseUrl(AppConstants.defaultBaseUrl);
                  await catalog.loadEverything(force: true);
                },
                child: const Text('بازنشانی'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.refresh),
            title: const Text('دریافت مجدد فهرست'),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              await catalog.loadEverything(force: true);
              if (!mounted) return;
              messenger.showSnackBar(
                  const SnackBar(content: Text('فهرست به‌روزرسانی شد.')));
            },
          ),
          const Divider(height: 32),
          const Text('ظاهر',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'dark', label: Text('تاریک')),
              ButtonSegment(value: 'light', label: Text('روشن')),
              ButtonSegment(value: 'system', label: Text('سیستم')),
            ],
            selected: {settings.themeModeName},
            onSelectionChanged: (s) => settings.setThemeModeName(s.first),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('مشکی خالص (AMOLED)'),
            value: settings.isAmoled,
            onChanged: settings.setAmoled,
          ),
          const Divider(height: 32),
          const Text('حافظه پنهان',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          FutureBuilder<int>(
            future: CacheManager.instance.totalBytes(),
            builder: (context, snap) {
              final mb = ((snap.data ?? 0) / (1024 * 1024)).toStringAsFixed(1);
              return Text('حجم استفاده‌شده: $mb مگابایت');
            },
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            // ignore: deprecated_member_use
            value: settings.cacheLimitMb,
            decoration: const InputDecoration(
                labelText: 'حداکثر حجم حافظه پنهان',
                border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 200, child: Text('200 مگابایت')),
              DropdownMenuItem(value: 500, child: Text('500 مگابایت')),
              DropdownMenuItem(value: 1000, child: Text('1000 مگابایت')),
              DropdownMenuItem(value: 2000, child: Text('2000 مگابایت')),
            ],
            onChanged: (v) {
              if (v != null) settings.setCacheLimitMb(v);
            },
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('پاک کردن حافظه پنهان؟'),
                  content: const Text('همه آهنگ‌های دانلودشده حذف می‌شوند.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('انصراف')),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('پاک کن')),
                  ],
                ),
              );
              if (ok == true) {
                await CacheManager.instance.clearAll();
                if (!mounted) return;
                setState(() {});
                messenger.showSnackBar(
                    const SnackBar(content: Text('حافظه پنهان پاک شد.')));
              }
            },
            icon: const Icon(Icons.delete_outline),
            label: const Text('پاک کردن حافظه پنهان'),
          ),
          const Divider(height: 32),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.directions_car),
            title: const Text('حالت رانندگی'),
            onTap: () => Navigator.pushNamed(context, '/driving'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline),
            title: const Text('درباره نکا صدا'),
            subtitle: const Text('توسعه‌دهنده: Melika • نسخه 1.0.0'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'نکا صدا',
              applicationVersion: '1.0.0',
              applicationLegalese: 'توسعه‌دهنده: Melika',
            ),
          ),
        ],
      ),
    );
  }
}