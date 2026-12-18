import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/cover_image.dart';
import '../widgets/mini_player.dart';
import '../widgets/song_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  @override void initState() { super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<CatalogProvider>().loadEverything()); }

  @override Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final lib = context.watch<LibraryProvider>();
    final player = context.watch<PlayerProvider>();
    final s = Theme.of(context).colorScheme;
    final recent = lib.recentSongs.take(6).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('نکا صدا'), actions: [
        IconButton(icon: const Icon(Icons.search_rounded), onPressed: () => Navigator.pushNamed(context, '/search')),
        IconButton(icon: const Icon(Icons.library_music_rounded), onPressed: () => Navigator.pushNamed(context, '/library')),
        IconButton(icon: const Icon(Icons.directions_car_rounded), onPressed: () => Navigator.pushNamed(context, '/driving')),
        IconButton(icon: const Icon(Icons.settings_rounded), onPressed: () => Navigator.pushNamed(context, '/settings')),
      ]),
      body: RefreshIndicator(
        onRefresh: () => catalog.loadEverything(force: true),
        child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.only(bottom: 16), children: [
          Container(
            margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: AppTheme.heroGradient(s)),
            child: Row(children: [
              ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.asset('assets/icon.png', width: 64, height: 64)),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('به نکا صدا خوش آمدید', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(player.currentSong != null ? 'در حال پخش: ${player.currentSong!.title}' : 'موسیقی مازنی، هر جا که هستی',
                  style: const TextStyle(color: Colors.white70), maxLines: 1, overflow: TextOverflow.ellipsis),
              ])),
            ]),
          ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.05, end: 0),
          if (catalog.error != null && catalog.artists.isEmpty)
            Padding(padding: const EdgeInsets.all(16), child: Column(children: [
              Text(catalog.error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: () => catalog.loadEverything(force: true), child: const Text('تلاش مجدد')),
            ])),
          _header('هنرمندان', onAll: () => Navigator.pushNamed(context, '/artists')),
          SizedBox(height: 140, child: ListView.builder(
            scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: catalog.artists.length,
            itemBuilder: (c, i) { final a = catalog.artists[i];
              return GestureDetector(onTap: () => Navigator.pushNamed(context, '/artist_details', arguments: a.id),
                child: Container(width: 104, margin: const EdgeInsets.only(left: 14),
                  child: Column(children: [
                    Container(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppTheme.gold, width: 2)),
                      child: CoverImage(url: a.absolutePhotoUrl(catalog.baseUrl), size: 88, radius: 44)),
                    const SizedBox(height: 8),
                    Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
                  ])));
            })),
          const SizedBox(height: 20),
          _header('سبک‌ها'),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Wrap(spacing: 8, runSpacing: 8,
            children: AppConstants.genreLabels.entries.map((e) => ActionChip(
              avatar: const Icon(Icons.music_note, size: 16), label: Text(e.value),
              onPressed: () => Navigator.pushNamed(context, '/genre', arguments: e.key))).toList())),
          if (recent.isNotEmpty) ...[ const SizedBox(height: 20), _header('اخیراً پخش‌شده'),
            ...recent.asMap().entries.map((e) => SongTile(song: e.value, index: e.key, queue: recent)) ],
        ]),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }

  Widget _header(String t, {VoidCallback? onAll}) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(t, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      if (onAll != null) TextButton(onPressed: onAll, child: const Text('مشاهده همه')),
    ]));
}