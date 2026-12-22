import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/core.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class EqualizerScreen extends StatefulWidget {
  const EqualizerScreen({super.key});
  @override
  State<EqualizerScreen> createState() => _EqualizerScreenState();
}

class _EqualizerScreenState extends State<EqualizerScreen> {
  final List<double> _bands = List.filled(10, 0.0);
  String _currentPreset = 'Flat';

  static const Map<String, List<double>> _presets = {
    'Flat': [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    'Pop': [0, 2, 4, 5, 6, 5, 4, 2, 0, -2],
    'Rock': [5, 4, 3, 2, 0, -1, 2, 3, 4, 5],
    'Jazz': [3, 2, 1, 2, 0, -1, 0, 1, 2, 3],
    'Classical': [4, 3, 2, 1, 0, 0, 1, 2, 3, 4],
    'Bass Boost': [6, 5, 4, 3, 2, 0, 0, 0, 0, 0],
    'Treble Boost': [0, 0, 0, 0, 0, 2, 3, 4, 5, 6],
    'Vocal': [-2, -1, 0, 2, 4, 4, 2, 0, -1, -2],
    'Electronic': [4, 3, 2, 3, 0, -2, 2, 3, 4, 3],
    'Hip-Hop': [5, 4, 3, 2, 1, 0, 1, 2, 3, 4],
  };

  @override
  void initState() {
    super.initState();
    final player = context.read<PlayerProvider>();
    final bands = player.equalizerBands;
    if (bands.isNotEmpty) {
      for (var i = 0; i < 10 && i < bands.length; i++) {
        _bands[i] = bands[i];
      }
    }
  }

  void _applyPreset(String name) {
    setState(() {
      _currentPreset = name;
      final preset = _presets[name]!;
      for (var i = 0; i < 10; i++) {
        _bands[i] = preset[i].toDouble();
      }
    });
    final player = context.read<PlayerProvider>();
    player.setEqualizerBands(_bands);
    Haptics.medium();
  }

  void _onBandChanged(int index, double value) {
    setState(() {
      _bands[index] = value;
      _currentPreset = 'Custom';
    });
    final player = context.read<PlayerProvider>();
    player.setEqualizerBands(_bands);
  }

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('اکولایزر', style: TextStyle(fontFamily: 'Lalezar', fontSize: 24, color: AppTheme.amberVivid)),
        actions: [
          TextButton(
            onPressed: () {
              _applyPreset('Flat');
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ریست شد')));
            },
            child: const Text('ریست', style: TextStyle(color: AppTheme.amberVivid)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // پریست‌ها
          const Text('پریست‌های آماده', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.amberVivid)),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _presets.keys.length,
              separatorBuilder: (c, i) => const SizedBox(width: 8),
              itemBuilder: (c, i) {
                final name = _presets.keys.elementAt(i);
                final isSelected = name == _currentPreset;
                return FilterChip(
                  label: Text(name, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 10),
                  visualDensity: VisualDensity.compact,
                  selected: isSelected,
                  onSelected: (v) => _applyPreset(name),
                  selectedColor: AppTheme.amberVivid,
                  labelStyle: TextStyle(color: isSelected ? AppTheme.tealDeep : s.onSurface),
                  backgroundColor: s.surfaceContainerHighest,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // اسلایدرهای باند
          const Text('تنظیم دستی', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.amberVivid)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: s.surfaceContainerHighest.withValues(alpha: .5),
              border: Border.all(color: AppTheme.amberVivid.withValues(alpha: .3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(10, (i) => _BandSlider(index: i, value: _bands[i], onChanged: (v) => _onBandChanged(i, v))),
            ),
          ),
          const SizedBox(height: 24),

          // فرکانس‌ها
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
              Text('16K', style: TextStyle(fontSize: 10, color: Colors.white54)),
              Text('8K', style: TextStyle(fontSize: 10, color: Colors.white54)),
              Text('4K', style: TextStyle(fontSize: 10, color: Colors.white54)),
              Text('2K', style: TextStyle(fontSize: 10, color: Colors.white54)),
              Text('1K', style: TextStyle(fontSize: 10, color: Colors.white54)),
              Text('500', style: TextStyle(fontSize: 10, color: Colors.white54)),
              Text('250', style: TextStyle(fontSize: 10, color: Colors.white54)),
              Text('125', style: TextStyle(fontSize: 10, color: Colors.white54)),
              Text('64', style: TextStyle(fontSize: 10, color: Colors.white54)),
              Text('32', style: TextStyle(fontSize: 10, color: Colors.white54)),
             ],
            ),
          ),
          const SizedBox(height: 32),

          // Auto EQ بر اساس ژانر
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(colors: [AppTheme.teal.withValues(alpha: .3), AppTheme.amberVivid.withValues(alpha: .2)]),
              border: Border.all(color: AppTheme.teal.withValues(alpha: .5)),
            ),
            child: Row(children: [
              Icon(Icons.auto_awesome_rounded, color: AppTheme.amberVivid, size: 32),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Auto EQ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('تنظیم خودکار بر اساس ژانر آهنگ', style: TextStyle(fontSize: 12, color: Colors.white70)),
              ])),
              Switch(
                value: context.watch<PlayerProvider>().autoEq,
                onChanged: (v) {
                  context.read<PlayerProvider>().setAutoEq(v);
                  Haptics.selection();
                },
                activeThumbColor: AppTheme.amberVivid,
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _BandSlider extends StatelessWidget {
  final int index;
  final double value;
  final ValueChanged<double> onChanged;
  const _BandSlider({required this.index, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${value > 0 ? "+" : ""}${value.toInt()}', style: TextStyle(fontSize: 11, color: value == 0 ? Colors.white54 : AppTheme.amberVivid, fontWeight: FontWeight.w700)),
        SizedBox(
          height: 180,
          child: RotatedBox(
            quarterTurns: 3,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppTheme.amberVivid,
                inactiveTrackColor: Colors.white24,
                thumbColor: AppTheme.amberVivid,
                trackHeight: 4,
                overlayColor: AppTheme.amberVivid.withValues(alpha: .2),
              ),
              child: Slider(value: value, min: -12, max: 12, divisions: 24, onChanged: onChanged),
            ),
          ),
        ),
      ],
    );
  }
}