import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/icons/app_icons.dart';
import '../../core/utils/haptics.dart';

class MazandaranMode extends StatelessWidget {
  const MazandaranMode({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حالت مازندران')),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        const Center(child: Text('صدای محیطی مازندران', style: TextStyle(fontFamily: 'Lalezar', fontSize: 24, color: AppTheme.amberVivid))),
        const SizedBox(height: 8),
        const Center(child: Text('یکی از فضاها را انتخاب کن', style: TextStyle(color: Colors.white70))),
        const SizedBox(height: 24),
        _modeCard(context, 'جنگل هیرکانی', 'صدای پرنده‌ها و باد درختان', 'forest', AppTheme.teal),
        const SizedBox(height: 12),
        _modeCard(context, 'دریای خزر', 'موج‌های آرام ساحل', 'sea', AppTheme.lagoon),
        const SizedBox(height: 12),
        _modeCard(context, 'کوهستان', 'سکوت و آرامش کوه', 'mountain', AppTheme.card),
        const SizedBox(height: 24),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: AppTheme.card), child: const Text('💡 نکته: این صداها به‌عنوان لایهٔ دوم روی آهنگ پخش می‌شوند و تجربهٔ گوش‌دادن را طبیعی‌تر می‌کنند.', style: TextStyle(color: Colors.white70, fontSize: 12))),
      ]),
    );
  }
  Widget _modeCard(BuildContext c, String title, String desc, String id, Color color) {
    return InkWell(onTap: () { Haptics.selection(); ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text('حالت $title فعال شد (به زودی)'))); }, child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: LinearGradient(colors: [color.withValues(alpha: .3), color.withValues(alpha: .1)]), border: Border.all(color: color.withValues(alpha: .5))), child: Row(children: [AppIcon('music', size: 32, color: color), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontFamily: 'Lalezar', fontSize: 18, color: Colors.white)), Text(desc, style: const TextStyle(color: Colors.white70, fontSize: 12))]))])));
  }
}