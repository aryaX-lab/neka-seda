import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/settings_provider.dart';
import '../services/cache_manager.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final pl = context.read<PlaylistProvider>();
    final cache = context.read<CacheManager>();

    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          const Divider(height: 1),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('منبع داده',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          _BaseUrlTile(settings: settings),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('به‌روزرسانی لیست آهنگ‌ها'),
            subtitle: Text('وضعیت: ${pl.loading ? "در حال بارگذاری..." : "آماده"}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await pl.refresh();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(pl.error ?? 'لیست به‌روز شد.')),
                );
              }
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('حافظه نهان',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          _CacheLimitTile(settings: settings),
          ListTile(
            leading: const Icon(Icons.storage),
            title: const Text('فضای مصرفی'),
            subtitle: Text(Formatters.fileSize(cache.totalCachedBytes())),
          ),
          ListTile(
            leading: const Icon(Icons.delete_sweep),
            title: const Text('پاک کردن همه حافظه نهان'),
            onTap: () => _confirmClear(context, cache),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('ظاهر',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          _ThemeTile(settings: settings),
          SwitchListTile(
            secondary: const Icon(Icons.contrast),
            title: const Text('حالت AMOLED'),
            subtitle: const Text('پس‌زمینه کاملاً سیاه برای نمایشگر OLED'),
            value: settings.amoled,
            onChanged: (v) => settings.setAmoled(v),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('درباره',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text(AppConstants.appName),
            subtitle: const Text('نسخه ${AppConstants.appVersion}'),
          ),
          const ListTile(
            leading: Icon(Icons.person),
            title: Text('توسعه‌دهنده'),
            subtitle: Text(AppConstants.developerName),
          ),
          const ListTile(
            leading: Icon(Icons.lock),
            title: Text('حریم خصوصی'),
            subtitle: Text(
                'هیچ داده‌ای به سرور ارسال نمی‌شود. همه اطلاعات محلی ذخیره می‌گردد.'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext ctx, CacheManager cache) async {
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('پاک کردن حافظه نهان'),
        content: const Text('آیا مطمئنید؟ همه فایل‌های دانلودشده حذف می‌شوند.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('لغو')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حذف')),
        ],
      ),
    );
    if (ok == true) {
      await cache.clearAllCache();
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(content: Text('حافظه نهان پاک شد.')),
        );
      }
    }
  }
}

class _BaseUrlTile extends StatefulWidget {
  final SettingsProvider settings;
  const _BaseUrlTile({required this.settings});

  @override
  State<_BaseUrlTile> createState() => _BaseUrlTileState();
}

class _BaseUrlTileState extends State<_BaseUrlTile> {
  late TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.settings.baseUrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.dns),
      title: const Text('آدرس سرور (baseUrl)'),
      subtitle: Text(widget.settings.baseUrl),
      trailing: const Icon(Icons.edit),
      onTap: () async {
        _ctrl.text = widget.settings.baseUrl;
        final saved = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('ویرایش آدرس سرور'),
            content: TextField(
              controller: _ctrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(hintText: 'https://host.com'),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('لغو')),
              FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('ذخیره')),
            ],
          ),
        );
        if (saved == true) {
          await widget.settings.setBaseUrl(_ctrl.text);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('آدرس ذخیره شد. لیست را به‌روزرسانی کنید.')),
            );
          }
        }
      },
    );
  }
}

class _CacheLimitTile extends StatelessWidget {
  final SettingsProvider settings;
  const _CacheLimitTile({required this.settings});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.memory),
      title: const Text('حداکثر حجم حافظه نهان'),
      subtitle: Text('${settings.cacheLimitMb} مگابایت'),
      onTap: () async {
        final val = await showDialog<int>(
          context: context,
          builder: (_) => _NumberDialog(initial: settings.cacheLimitMb),
        );
        if (val != null) await settings.setCacheLimitMb(val);
      },
    );
  }
}

class _NumberDialog extends StatefulWidget {
  final int initial;
  const _NumberDialog({required this.initial});

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late TextEditingController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initial.toString());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('حد حافظه نهان (MB)'),
      content: TextField(
        controller: _ctrl,
        keyboardType: TextInputType.number,
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('لغو')),
        FilledButton(
            onPressed: () =>
                Navigator.pop(context, int.tryParse(_ctrl.text)),
            child: const Text('ذخیره')),
      ],
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final SettingsProvider settings;
  const _ThemeTile({required this.settings});

  @override
  Widget build(BuildContext context) {
    String label() {
      switch (settings.themeMode) {
        case ThemeMode.dark:
          return 'تاریک';
        case ThemeMode.light:
          return 'روشن';
        case ThemeMode.system:
          return 'سیستم';
      }
    }

    return ListTile(
      leading: const Icon(Icons.palette),
      title: const Text('تم برنامه'),
      subtitle: Text(label()),
      onTap: () async {
        final mode = await showDialog<ThemeMode>(
          context: context,
          builder: (_) => SimpleDialog(
            title: const Text('انتخاب تم'),
            children: [
              SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, ThemeMode.dark),
                  child: const Text('تاریک')),
              SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, ThemeMode.light),
                  child: const Text('روشن')),
              SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, ThemeMode.system),
                  child: const Text('هماهنگ با سیستم')),
            ],
          ),
        );
        if (mode != null) await settings.setThemeMode(mode);
      },
    );
  }
}