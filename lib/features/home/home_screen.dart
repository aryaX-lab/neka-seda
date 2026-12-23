import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/catalog_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/liquid_glass.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../widgets/cover_image.dart';
import '../../widgets/empty_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogProvider>();

    if (cat.loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('نکا صدا')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (cat.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('نکا صدا')),
        body: EmptyState(icon: Icons.cloud_off_rounded, text: cat.error!),
      );
    }

    return Scaffold(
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
                      Text('وجود شما امسه افتخاره', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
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
              _bento(context, 'دانلودها', Icons.download_rounded, AppTheme.lagoon, '/downloads_tab'),
              _bento(context, 'آمار من', Icons.insights_rounded, AppTheme.amberVivid, '/stats_tab'),
              _bento(context, 'Wrapped', Icons.celebration_rounded, AppTheme.orchid, '/wrapped'),
            ],
          ),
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