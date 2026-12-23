import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/player_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptics.dart';
import '../../core/utils/formatters.dart';

class EqualizerScreen extends StatelessWidget {
  const EqualizerScreen({super.key});
  static const Map<String, List<double>> presets = {
    'صاف': [0,0,0,0,0,0,0,0,0,0],
    'باس': [6,5,4,2,0,0,0,0,0,0],
    'راک': [4,3,2,0,-1,0,2,3,4,4],
    'پاپ': [-1,0,2,3,3,2,0,-1,-1,-1],
    'جاز': [3,2,1,2,-1,-1,0,1,2,3],
    'کلاسیک': [4,3,2,0,-1,-1,0,2,3,4],
    'شوتی': [5,4,3,2,0,-2,2,3,4,4],
    'جاده‌ای': [0,2,4,5,6,5,4,2,0,-2],
    'آرامش': [-2,-1,0,1,2,1,0,-1,-2,-3],
    'جنگل': [-3,-2,-1,0,1,2,1,0,-1,-2],
    'دریا': [2,1,0,-1,-2,-1,0,1,2,3],
  };
  @override
  Widget build(BuildContext context) {
    final st = context.watch<SettingsProvider>();
    final p = context.read<PlayerProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('اکولایزر'), actions: [
        TextButton(onPressed: () { Haptics.selection(); st.setEqBands(List.filled(10, 0)); _send(st, p); }, child: const Text('ریست')),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('پریست‌های آماده', style: TextStyle(fontFamily: 'Estedad', fontSize: 18, color: AppTheme.amberVivid)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: presets.entries.map((e) {
          return FilterChip(
            label: Text(e.key, style: const TextStyle(fontSize: 11)),
            selected: false,
            onSelected: (v) { Haptics.selection(); st.setEqBands(List<double>.from(e.value)); _send(st, p); },
          );
        }).toList()),
        const SizedBox(height: 24),
        const Text('تنظیم دستی', style: TextStyle(fontFamily: 'Estedad', fontSize: 18, color: AppTheme.amberVivid)),
        const SizedBox(height: 12),
        SizedBox(height: 220, child: Row(children: List.generate(10, (i) {
          return Expanded(child: Column(children: [
            Text(FaNum.count(st.eqBands[i].round()), style: const TextStyle(fontSize: 10, color: Colors.white54)),
            Expanded(child: RotatedBox(quarterTurns: 3, child: Slider(
              min: -12, max: 12, value: st.eqBands[i].clamp(-12, 12).toDouble(),
              onChanged: (v) { final b = List<double>.from(st.eqBands); b[i] = v; st.setEqBands(b); _send(st, p); },
            ))),
          ]));
        }))),
        const SizedBox(height: 16),
        SwitchListTile(title: const Text('اکولایزر خودکار'), subtitle: const Text('انتخاب هوشمند بهترین تنظیم بر اساس ریتم و تن آهنگ'), value: st.autoEq, onChanged: (v) { Haptics.selection(); st.setAutoEq(v); }),
      ]),
    );
  }
  void _send(SettingsProvider st, PlayerProvider p) {
    const ch = MethodChannel('neka/eq');
    ch.invokeMethod('init', {'sessionId': p.sessionId});
    ch.invokeMethod('setBands', {'bands': st.eqBands});
    ch.invokeMethod('setEnabled', {'enabled': true});
  }
}