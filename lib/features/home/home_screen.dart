import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/catalog_provider.dart';
import '../../services/notifications.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/gradients.dart';
import '../../core/theme/liquid_glass.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../core/icons/app_icons.dart';
import '../../widgets/cover_image.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogProvider>();
    final notify = context.watch<Notify>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('نکا صدا'),
        actions: [
          Stack(children: [
            IconButton(icon: const AppIcon('bell', color: AppTheme.amberVivid), onPressed: () { notify.markAllRead(); Navigator.pushNamed(context, '/notifications'); }),
            if (notify.unread > 0) Positioned(right: 6, top: 6, child: Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: AppTheme.danger, shape: BoxShape.circle), child: Text(FaNum.count(notify.unread), style: const TextStyle(fontSize: 9, color: Colors.white)))),
          ]),
          IconButton(icon: const AppIcon('car', color: AppTheme.amberVivid), onPressed: () => Navigator.pushNamed(context, '/driving')),
          IconButton(icon: const AppIcon('settings', color: AppTheme.amberVivid), onPressed: () => Navigator.pushNamed(context, '/settings')),
        ],
      ),
      body: Container(decoration: const BoxDecoration(gradient: AppGradients.mesh), child: Stack(children: [
        Positioned.fill(child: DecoratedBox(decoration: const BoxDecoration(gradient: AppGradients.aurora))),
        ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 170), children: [
          Glass(radius: 28, blur: 18, child: Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.asset('assets/icon.png', width: 64, height: 64, errorBuilder: (c, e, s) => const SizedBox(width: 64, height: 64))),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('به نکا صدا خوش آمدید', style: TextStyle(fontFamily: 'Lalezar', fontSize: 22, color: Colors.white)),
              const SizedBox(height: 6),
              Row(children: [
                const AppIcon('heart', size: 20, color: AppTheme.danger),
                const SizedBox(width: 6),
                Expanded(child: Text('وجود شما امسه افتخاره', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.goldLight))),
              ]),
              const SizedBox(height: 4),
              const Text('موسیقی مازنی همیشه تو جیبته', style: TextStyle(fontFamily: 'Vazirmatn', color: Colors.white54, fontSize: 11)),
            ])),
          ])).animate().fadeIn(duration: 400.ms).slideY(begin: .1, end: 0),
          const SizedBox(height: 20),
          if (cat.loading) const Padding(padding: EdgeInsets.symmetric(vertical: 40), child: Center(child: CircularProgressIndicator()))
          else if (cat.error != null) _state(context, cat.error!)
          else ...[
            const Text('هنرمندان', style: TextStyle(fontFamily: 'Lalezar', fontSize: 22, color: AppTheme.amberVivid)),
            const SizedBox(height: 12),
            SizedBox(height: 110, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: cat.artists.length, separatorBuilder: (c, i) => const SizedBox(width: 14), itemBuilder: (c, i) {
              final a = cat.artists[i];
              return InkWell(onTap: () { Haptics.selection(); Navigator.pushNamed(context, '/artist', arguments: a.id); }, child: SizedBox(width: 84, child: Column(children: [CoverImage(url: a.absoluteCoverUrl(cat.baseUrl), size: 72, radius: 36), const SizedBox(height: 6), Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11))])));
            })),
            const SizedBox(height: 20),
            const Text('سبک‌ها', style: TextStyle(fontFamily: 'Lalezar', fontSize: 22, color: AppTheme.amberVivid)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: ['shotti', 'takdast', 'hamasi', 'jaddei', 'remix'].map((g) {
              final n = cat.byGenre(g).length;
              return ActionChip(label: Text('${genreFa(g)} (${FaNum.count(n)})'), onPressed: () { Haptics.selection(); Navigator.pushNamed(context, '/genre', arguments: g); });
            }).toList()),
            const SizedBox(height: 20),
            const Text('دسترسی سریع', style: TextStyle(fontFamily: 'Lalezar', fontSize: 22, color: AppTheme.amberVivid)),
            const SizedBox(height: 12),
            GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.7, children: [
              _bento(context, 'علاقه‌مندی‌ها', 'heart', AppTheme.danger, () => Navigator.pushNamed(context, '/shell_fav')),
              _bento(context, 'دانلودها', 'download', AppTheme.lagoon, () => Navigator.pushNamed(context, '/shell_dl')),
              _bento(context, 'آمار من', 'stats', AppTheme.amberVivid, () => Navigator.pushNamed(context, '/shell_stats')),
              _bento(context, 'سال‌نما', 'wrapped', AppTheme.orchid, () => Navigator.pushNamed(context, '/wrapped')),
            ]),
          ],
        ]),
      ])),
    );
  }
  Widget _state(BuildContext c, String msg) => Padding(padding: const EdgeInsets.symmetric(vertical: 30), child: Column(children: [const AppIcon('cloud', size: 56, color: AppTheme.amberVivid), const SizedBox(height: 14), Text(msg, style: const TextStyle(color: Colors.white70)), const SizedBox(height: 16), FilledButton.icon(onPressed: () { Haptics.selection(); c.read<CatalogProvider>().load(); }, icon: const AppIcon('refresh', size: 18, color: Colors.white), label: const Text('تلاش مجدد'))]));
  Widget _bento(BuildContext c, String t, String i, Color col, VoidCallback f) => Glass(radius: 24, blur: 14, child: InkWell(borderRadius: BorderRadius.circular(24), onTap: () { Haptics.selection(); f(); }, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [AppIcon(i, size: 30, color: col), const SizedBox(height: 8), Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))])));
}