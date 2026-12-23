import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/catalog_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/liquid_glass.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../widgets/cover_image.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogProvider>();

    return Scaffold(
      // AppBar همیشه با ۳ آیکون (رانندگی / اعلان / تنظیمات)
      appBar: AppBar(
        title: const Text('نکا صدا'),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_rounded), onPressed: () => Navigator.pushNamed(context, '/notifications')),
          IconButton(icon: const Icon(Icons.directions_car_rounded), onPressed: () => Navigator.pushNamed(context, '/driving')),
          IconButton(icon: const Icon(Icons.tune_rounded), onPressed: () => Navigator.pushNamed(context, '/settings')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          // کارت خوش‌آمدگویی + شعار: همیشه رندر می‌شود
          Glass(
            radius: 28,
            blur: 18,
            child: Row(
              children: [
                const CoverImage(url: '', size: 64, radius: 16),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('به نکا صدا خوش آمدید', style: TextStyle(fontFamily: 'Estedad', fontSize: 20, color: Colors.white)),
                      const SizedBox(height: 4),
                      const Text('وجود شما امسه افتخاره', style: TextStyle(fontFamily: 'Vazirmatn', color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 4),
                      const Text('موسیقی مازنی همیشه تو جیبته', style: TextStyle(fontFamily: 'Vazirmatn', color: Colors.white38, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // بخش داده‌ها: شرطی
          if (cat.loading)
            const Padding(padding: EdgeInsets.symmetric(vertical: 40), child: Center(child: CircularProgressIndicator()))
          else if (cat.error != null)
            _state(context, Icons.cloud_off_rounded, cat.error!, 'تلاش مجدد', () { Haptics.selection(); cat.load(); })
          else if (cat.artists.isEmpty)
            _state(context, Icons.inbox_rounded, 'هنوز هنرمندی در فهرست نیست', 'به‌روزرسانی', () { Haptics.selection(); cat.load(); })
          else ...[
            const Text('هنرمندان', style: TextStyle(fontFamily: 'Estedad', fontSize: 20, color: AppTheme.amberVivid)),
            const SizedBox(height: 12),
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: cat.artists.length,
                separatorBuilder: (c, i) => const SizedBox(width: 14),
                itemBuilder: (c, i) {
                  final a = cat.artists[i];
                  return InkWell(
                    onTap: () { Haptics.selection(); Navigator.pushNamed(context, '/artist', arguments: a.id); },
                    child: SizedBox(
                      width: 84,
                      child: Column(
                        children: [
                          CoverImage(url: a.absoluteCoverUrl(cat.baseUrl), size: 72, radius: 36),
                          const SizedBox(height: 6),
                          Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            const Text('سبک‌ها', style: TextStyle(fontFamily: 'Estedad', fontSize: 20, color: AppTheme.amberVivid)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['shotti', 'takdast', 'hamasi', 'jaddei', 'remix'].map((g) {
                final n = cat.byGenre(g).length;
                return ActionChip(
                  label: Text('$g (${FaNum.count(n)})'),
                  onPressed: () { Haptics.selection(); Navigator.pushNamed(context, '/genre', arguments: g); },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Text('دسترسی سریع', style: TextStyle(fontFamily: 'Estedad', fontSize: 20, color: AppTheme.amberVivid)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.7,
              children: [
                _bento(context, 'علاقه‌مندی‌ها', Icons.favorite_rounded, AppTheme.danger, '/favorites'),
                _bento(context, 'دانلودها', Icons.download_rounded, AppTheme.lagoon, '/shell'),
                _bento(context, 'آمار من', Icons.insights_rounded, AppTheme.amberVivid, '/shell'),
                _bento(context, 'Wrapped', Icons.celebration_rounded, AppTheme.orchid, '/wrapped'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _state(BuildContext c, IconData i, String msg, String btn, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        children: [
          Icon(i, size: 56, color: AppTheme.amberVivid.withValues(alpha: .6)),
          const SizedBox(height: 14),
          Text(msg, style: const TextStyle(color: Colors.white70, fontSize: 15)),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: onTap, icon: const Icon(Icons.refresh_rounded), label: Text(btn)),
        ],
      ),
    );
  }

  Widget _bento(BuildContext c, String t, IconData i, Color col, String r) {
    return Glass(
      radius: 24,
      blur: 14,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () { Haptics.selection(); Navigator.pushNamed(c, r); },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(i, color: col, size: 30),
            const SizedBox(height: 8),
            Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}