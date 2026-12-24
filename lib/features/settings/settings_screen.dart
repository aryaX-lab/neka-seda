import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../services/cache_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../core/icons/app_icons.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final st = context.watch<SettingsProvider>();
    final cm = context.watch<CacheManager>();
    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات')),
      body: ListView(padding: const EdgeInsets.only(bottom: 40), children: [
        ListTile(leading: const AppIcon('refresh', color: AppTheme.amberVivid), title: const Text('به‌روزرسانی فهرست'), onTap: () { context.read<CatalogProvider>().load(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('در حال به‌روزرسانی…'))); }),
        const Divider(),
        const Padding(padding: EdgeInsets.all(16), child: Text('ظاهر', style: TextStyle(color: AppTheme.amberVivid, fontWeight: FontWeight.w800))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: SegmentedButton<ThemeMode>(segments: const [ButtonSegment(value: ThemeMode.dark, label: Text('تاریک')), ButtonSegment(value: ThemeMode.light, label: Text('روشن')), ButtonSegment(value: ThemeMode.system, label: Text('سیستم'))], selected: {st.themeMode}, onSelectionChanged: (x) { Haptics.selection(); st.setThemeMode(x.first); })),
        SwitchListTile(title: const Text('مشکی خالص (AMOLED)'), value: st.amoled, onChanged: (v) { Haptics.selection(); st.setAmoled(v); }),
        SwitchListTile(title: const Text('ویژوالایزر'), value: st.visualizer, onChanged: (v) { Haptics.selection(); st.setVisualizer(v); }),
        SwitchListTile(title: const Text('دانلود خودکار علاقه‌مندی‌ها'), value: st.autoCacheFav, onChanged: (v) { Haptics.selection(); st.setAutoCacheFav(v); }),
        const Divider(),
        const Padding(padding: EdgeInsets.all(16), child: Text('حافظه پنهان', style: TextStyle(color: AppTheme.amberVivid, fontWeight: FontWeight.w800))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text('حجم: ${FaNum.fa((cm.totalSize() / 1048576).toStringAsFixed(1))} مگابایت')),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('سقف کش: ${FaNum.count(st.cacheCapMb)} مگابایت', style: const TextStyle(fontSize: 12, color: Colors.white70)), Slider(min: 100, max: 2000, divisions: 19, value: st.cacheCapMb.toDouble(), onChanged: (v) { st.setCacheCap(v.round()); })])),
        Padding(padding: const EdgeInsets.all(16), child: OutlinedButton.icon(onPressed: () async { final msg = ScaffoldMessenger.of(context); await cm.clear(); msg.showSnackBar(const SnackBar(content: Text('پاک شد.'))); }, icon: const AppIcon('trash', size: 18, color: AppTheme.amberVivid), label: const Text('پاک کردن حافظه پنهان'))),
        const Divider(),
        const Padding(padding: EdgeInsets.all(16), child: Text('پخش', style: TextStyle(color: AppTheme.amberVivid, fontWeight: FontWeight.w800))),
        SwitchListTile(title: const Text('Crossfade'), subtitle: Text('محو شدن تدریجی بین آهنگ‌ها (${FaNum.count(st.crossfadeSec)} ثانیه)'), value: st.crossfade, onChanged: (v) { Haptics.selection(); st.setCrossfade(v); }),
        if (st.crossfade) Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Slider(min: 1, max: 10, divisions: 9, value: st.crossfadeSec.toDouble(), label: '${FaNum.count(st.crossfadeSec)}s', onChanged: (v) { st.setCrossfadeSec(v.round()); })),
        SwitchListTile(title: const Text('Normalization'), subtitle: const Text('تنظیم خودکار سطح ولوم'), value: st.normalization, onChanged: (v) { Haptics.selection(); st.setNormalization(v); }),
        const Divider(),
        const Padding(padding: EdgeInsets.all(16), child: Text('کنترل حرکتی', style: TextStyle(color: AppTheme.amberVivid, fontWeight: FontWeight.w800))),
        SwitchListTile(title: const Text('Shake to Shuffle'), subtitle: const Text('تکان دادن گوشی = آهنگ تصادفی'), value: st.shakeToShuffle, onChanged: (v) { Haptics.selection(); st.setShakeToShuffle(v); }),
        SwitchListTile(title: const Text('Proximity Volume'), subtitle: const Text('نزدیک کردن به گوش = ولوم 85dB'), value: st.proximityVolume, onChanged: (v) { Haptics.selection(); st.setProximityVolume(v); }),
        const Divider(),
        ListTile(leading: const AppIcon('eq', color: AppTheme.amberVivid), title: const Text('اکولایزر'), onTap: () => Navigator.pushNamed(context, '/equalizer')),
        ListTile(leading: const AppIcon('sleep', color: AppTheme.amberVivid), title: const Text('تایمر خواب'), onTap: () => Navigator.pushNamed(context, '/now_playing')),
        ListTile(leading: const AppIcon('car', color: AppTheme.amberVivid), title: const Text('حالت رانندگی'), onTap: () => Navigator.pushNamed(context, '/driving')),
        ListTile(leading: const AppIcon('info', color: AppTheme.amberVivid), title: const Text('درباره نکا صدا'), onTap: () => Navigator.pushNamed(context, '/about')),
      ]),
    );
  }
}