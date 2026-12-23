import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/cache_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات')),
      body: ListView(
        children: [
          const Padding(padding: EdgeInsets.all(16), child: Text('ظاهر', style: TextStyle(color: AppTheme.amberVivid, fontWeight: FontWeight.w800))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.dark, label: Text('تاریک')),
                ButtonSegment(value: ThemeMode.light, label: Text('روشن')),
                ButtonSegment(value: ThemeMode.system, label: Text('سیستم')),
              ],
              selected: {st.themeMode},
              onSelectionChanged: (x) { Haptics.selection(); st.setThemeMode(x.first); },
            ),
          ),
          SwitchListTile(title: const Text('مشکی خالص (AMOLED)'), value: st.amoled, onChanged: (v) { Haptics.selection(); st.setAmoled(v); }),
          SwitchListTile(title: const Text('ویژوالایزر'), value: st.visualizer, onChanged: (v) { Haptics.selection(); st.setVisualizer(v); }),
          SwitchListTile(title: const Text('دانلود خودکار علاقه‌مندی‌ها'), value: st.autoCacheFav, onChanged: (v) { Haptics.selection(); st.setAutoCacheFav(v); }),
          const Divider(),
          const Padding(padding: EdgeInsets.all(16), child: Text('حافظه پنهان', style: TextStyle(color: AppTheme.amberVivid, fontWeight: FontWeight.w800))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('حجم: ${FaNum.fa((CacheManager.instance.totalSize() / 1048576).toStringAsFixed(1))} مگابایت'),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              onPressed: () async {
                final msg = ScaffoldMessenger.of(context);
                await CacheManager.instance.clear();
                msg.showSnackBar(const SnackBar(content: Text('پاک شد.')));
              },
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('پاک کردن حافظه پنهان'),
            ),
          ),
          const Divider(),
          ListTile(leading: const Icon(Icons.graphic_eq_rounded), title: const Text('اکولایزر'), onTap: () => Navigator.pushNamed(context, '/equalizer')),
          ListTile(leading: const Icon(Icons.directions_car_rounded), title: const Text('حالت رانندگی'), onTap: () => Navigator.pushNamed(context, '/driving')),
          ListTile(leading: const Icon(Icons.info_rounded), title: const Text('درباره نکا صدا'), onTap: () => Navigator.pushNamed(context, '/about')),
        ],
      ),
    );
  }
}