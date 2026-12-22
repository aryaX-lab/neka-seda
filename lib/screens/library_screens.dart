import '../utils/formatters.dart';
// lib/screens/library_screens.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/core.dart';
import '../services/core.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/persian_normalizer.dart';
import '../widgets/cover_image.dart';
import '../widgets/ui.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final catalog = context.read<CatalogProvider>();
      final player = context.read<PlayerProvider>();
      await catalog.loadEverything();
      if (player.currentSong == null) await player.resume(catalog.allSongs);
    });
  }

  static const Map<String, Color> _genreColors = {
    'shotti': AppTheme.gold,
    'takdast': AppTheme.lagoon,
    'hamasi': AppTheme.ember,
    'jaddei': AppTheme.moss,
    'remix': AppTheme.orchid,
  };

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final lib = context.watch<LibraryProvider>();
    final player = context.watch<PlayerProvider>();
    final s = Theme.of(context).colorScheme;
    final recent = lib.recentSongs.take(6).toList();
    final unread = NotificationCenter.unread();

    return AppShell(
      index: 0,
      child: RefreshIndicator(
        color: AppTheme.gold,
        onRefresh: () => catalog.loadEverything(force: true),
        child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.only(bottom: 24), children: [
          AppBar(
            title: Text('نکا صدا', style: TextStyle(fontFamily: 'Lalezar', fontSize: 26, color: AppTheme.gold)),
            actions: [
              _headerAction(icon: Icons.notifications_none_rounded, badge: unread, onTap: () => Navigator.pushNamed(context, '/notifications')),
              _headerAction(icon: Icons.directions_car_rounded, onTap: () => Navigator.pushNamed(context, '/driving')),
              _headerAction(icon: Icons.tune_rounded, onTap: () => Navigator.pushNamed(context, '/settings')),
            ],
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: AppTheme.hero(s),
              boxShadow: [BoxShadow(color: AppTheme.teal.withValues(alpha: .35), blurRadius: 24, offset: const Offset(0, 10))],
            ),
            child: Row(children: [
              Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: AppTheme.goldLight.withValues(alpha: .6), width: 1.5)),
                child: ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.asset('assets/icon.png', width: 66, height: 66)),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('به نکا صدا خوش آمدید', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text(AppConstants.slogan1, style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  player.currentSong != null ? 'در حال پخش: ${player.currentSong!.title}' : AppConstants.slogan2,
                  style: TextStyle(color: AppTheme.cream.withValues(alpha: .95), fontSize: 12),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                ),
              ])),
            ]),
          ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.06, end: 0, curve: Curves.easeOutBack),
          if (catalog.error != null && catalog.artists.isEmpty)
            Padding(padding: const EdgeInsets.all(16), child: Column(children: [
              Icon(Icons.wifi_off_rounded, size: 42, color: s.error),
              const SizedBox(height: 10),
              Text(catalog.error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(onPressed: () => catalog.loadEverything(force: true), icon: const Icon(Icons.refresh_rounded), label: const Text('تلاش مجدد')),
            ])),
          _sectionHeader('هنرمندان', onAll: () => Navigator.pushNamed(context, '/artists')),
          SizedBox(
            height: 148,
            child: catalog.artists.isEmpty
                ? Center(child: catalog.isLoading ? const CircularProgressIndicator() : const Text('هنرمندی یافت نشد'))
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: catalog.artists.length,
                    itemBuilder: (c, i) {
                      final a = catalog.artists[i];
                      return GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/artist_details', arguments: a.id),
                        child: Container(
                          width: 106, margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          child: Column(children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(colors: [AppTheme.gold, AppTheme.teal], begin: Alignment.topLeft, end: Alignment.bottomRight),
                                boxShadow: [BoxShadow(color: AppTheme.gold.withValues(alpha: .35), blurRadius: 14, offset: const Offset(0, 4))],
                              ),
                              child: CoverImage(url: a.absolutePhotoUrl(catalog.baseUrl), size: 86, radius: 43),
                            ),
                            const SizedBox(height: 8),
                            Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                          ]),
                        ),
                      );
                    }),
          ),
          _sectionHeader('سبک‌ها'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(spacing: 10, runSpacing: 10, children: AppConstants.genreLabels.entries.map((e) {
              final color = _genreColors[e.key] ?? AppTheme.gold;
              final count = catalog.byGenre(e.key).length;
              return GestureDetector(
                onTap: () { Haptics.selection(); Navigator.pushNamed(context, '/genre', arguments: e.key); },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [color.withValues(alpha: .24), color.withValues(alpha: .08)]),
                    border: Border.all(color: color.withValues(alpha: .6)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.music_note_rounded, color: color, size: 18),
                    const SizedBox(width: 8),
                    Text(e.value, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 14)),
                    const SizedBox(width: 6),
                    Text('($count)', style: TextStyle(color: color.withValues(alpha: .75), fontSize: 11)),
                  ]),
                ),
              );
            }).toList()),
          ),
          if (recent.isNotEmpty) ...[
            _sectionHeader('اخیراً پخش‌شده'),
            ...recent.asMap().entries.map((e) => SongTile(song: e.value, index: e.key, queue: recent)),
          ],
          _sectionHeader('دسترسی سریع'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              _quickAction(icon: Icons.favorite_rounded, label: 'علاقه‌مندی‌ها', color: AppTheme.danger, onTap: () => Navigator.pushNamed(context, '/library')),
              const SizedBox(width: 12),
              _quickAction(icon: Icons.download_rounded, label: 'دانلودها', color: AppTheme.lagoon, onTap: () => Navigator.pushNamed(context, '/downloads')),
              const SizedBox(width: 12),
              _quickAction(icon: Icons.insights_rounded, label: 'آمار من', color: AppTheme.gold, onTap: () => Navigator.pushNamed(context, '/stats')),
            ]),
          ),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }

  Widget _sectionHeader(String t, {VoidCallback? onAll}) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            Container(width: 4, height: 20, decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), gradient: const LinearGradient(colors: [AppTheme.gold, AppTheme.teal]))),
            const SizedBox(width: 10),
            Text(t, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          ]),
          if (onAll != null) TextButton(onPressed: onAll, child: const Text('مشاهده همه', style: TextStyle(color: AppTheme.gold))),
        ]));

  Widget _headerAction({required IconData icon, required VoidCallback onTap, int badge = 0}) => Stack(alignment: Alignment.center, children: [
        IconButton(icon: Icon(icon, color: AppTheme.amberVivid), onPressed: () { Haptics.selection(); onTap(); }),
        if (badge > 0)
          Positioned(
            top: 8, right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(color: AppTheme.danger, borderRadius: BorderRadius.circular(10)),
              child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
            ),
          ),
      ]);

  Widget _quickAction({required IconData icon, required String label, required Color color, required VoidCallback onTap}) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: color.withValues(alpha: .14), border: Border.all(color: color.withValues(alpha: .4))),
            child: Column(children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 6),
              Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
            ]),
          ),
        ));
}

class ArtistsScreen extends StatelessWidget {
  const ArtistsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    return AppShell(
      index: 0,
      child: Scaffold(
        appBar: AppBar(title: Text('هنرمندان', style: TextStyle(fontFamily: 'Lalezar', fontSize: 24, color: AppTheme.gold))),
        body: RefreshIndicator(
          onRefresh: () => catalog.loadIndex(force: true),
          child: catalog.artists.isEmpty
              ? ListView(physics: const AlwaysScrollableScrollPhysics(), children: [
                  Padding(padding: const EdgeInsets.all(32), child: Center(child: catalog.isLoading ? const CircularProgressIndicator() : const Text('هنرمندی یافت نشد.'))),
                ])
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: catalog.artists.length,
                  itemBuilder: (c, i) {
                    final a = catalog.artists[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CoverImage(url: a.absolutePhotoUrl(catalog.baseUrl), size: 56, radius: 28),
                        title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                        subtitle: Text('${catalog.archiveOf(a.id)?.songs.length ?? 0} آهنگ', style: TextStyle(fontSize: 12, color: AppTheme.cream)),
                        trailing: const Icon(Icons.chevron_left_rounded),
                        onTap: () => Navigator.pushNamed(context, '/artist_details', arguments: a.id),
                      ),
                    );
                  }),
        ),
      ),
    );
  }
}

class ArtistDetailsScreen extends StatefulWidget {
  final String artistId;
  const ArtistDetailsScreen({super.key, required this.artistId});
  @override
  State<ArtistDetailsScreen> createState() => _ArtistDetailsScreenState();
}

class _ArtistDetailsScreenState extends State<ArtistDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final catalog = context.read<CatalogProvider>();
      if (catalog.artists.isEmpty) {
        await catalog.loadEverything();
      } else {
        final a = catalog.artistById(widget.artistId);
        if (a != null) await catalog.loadArchive(a);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final a = catalog.artistById(widget.artistId);
    final songs = catalog.archiveOf(widget.artistId)?.songs ?? [];
    return Scaffold(
      appBar: AppBar(title: Text(a?.name ?? 'هنرمند', style: TextStyle(fontFamily: 'Lalezar', fontSize: 23, color: AppTheme.gold))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (a != null)
          Center(child: Column(children: [
            CoverImage(url: a.absolutePhotoUrl(catalog.baseUrl), size: 120, radius: 60),
            const SizedBox(height: 12),
            Text(a.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('${FaNum.count(songs.length)} آهنگ', style: const TextStyle(fontSize: 13, color: AppTheme.cream)),
          ])),
        const SizedBox(height: 16),
        if (songs.isNotEmpty)
          FilledButton.icon(
            onPressed: () async {
              final nav = Navigator.of(context);
              final player = context.read<PlayerProvider>();
              await player.playSongs(songs, 0, catalog.baseUrl);
              nav.pushNamed('/now_playing');
            },
            icon: const Icon(Icons.play_arrow_rounded), label: const Text('پخش همه'),
          ),
        const SizedBox(height: 8),
        if (catalog.isLoading && songs.isEmpty) const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
        if (!catalog.isLoading && songs.isEmpty) const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('آهنگی یافت نشد.'))),
        ...songs.asMap().entries.map((e) => SongTile(song: e.value, index: e.key, queue: songs)),
      ]),
    );
  }
}

class GenreScreen extends StatelessWidget {
  final String genreKey;
  const GenreScreen({super.key, required this.genreKey});
  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final songs = catalog.byGenre(genreKey);
    final label = AppConstants.genreLabels[genreKey] ?? genreKey;
    return Scaffold(
      appBar: AppBar(title: Text('سبک: $label', style: TextStyle(fontFamily: 'Lalezar', fontSize: 23, color: AppTheme.gold))),
      body: songs.isEmpty
          ? const Center(child: Text('آهنگی در این سبک موجود نیست.'))
          : ListView.builder(padding: const EdgeInsets.symmetric(vertical: 8), itemCount: songs.length, itemBuilder: (c, i) => SongTile(song: songs[i], index: i, queue: songs)),
    );
  }
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _c = TextEditingController();
  String _q = '';
  String _genre = '';
  String _artist = '';

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final lib = context.watch<LibraryProvider>();
    final nq = PersianNormalizer.normalize(_q);
    final results = catalog.allSongs.where((s) {
      final t = PersianNormalizer.normalize(s.title);
      final a = PersianNormalizer.normalize(s.artist);
      final okQ = nq.isEmpty || t.contains(nq) || a.contains(nq);
      final okG = _genre.isEmpty || s.genre == _genre;
      final okA = _artist.isEmpty || s.artist == _artist;
      return okQ && okG && okA;
    }).toList();

    return AppShell(
      index: 2,
      child: Scaffold(
        appBar: AppBar(title: Text('جستجو', style: TextStyle(fontFamily: 'Lalezar', fontSize: 24, color: AppTheme.gold))),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _c,
              decoration: InputDecoration(
                hintText: 'جستجوی آهنگ یا هنرمند…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _q.isEmpty
                    ? null
                    : IconButton(icon: const Icon(Icons.clear_rounded), onPressed: () { _c.clear(); setState(() => _q = ''); }),
              ),
              onChanged: (v) => setState(() => _q = v),
              onSubmitted: (v) => lib.addSearch(v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _genre.isEmpty ? null : _genre,
                  hint: const Text('سبک'),
                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('همه سبک‌ها')),
                    ...AppConstants.genreLabels.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))),
                  ],
                  onChanged: (v) => setState(() => _genre = v ?? ''),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _artist.isEmpty ? null : _artist,
                  hint: const Text('هنرمند'),
                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('همه هنرمندان')),
                    ...catalog.artists.map((a) => DropdownMenuItem(value: a.name, child: Text(a.name))),
                  ],
                  onChanged: (v) => setState(() => _artist = v ?? ''),
                ),
              ),
            ]),
          ),
          if (lib.searchHistory.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(spacing: 6, runSpacing: 6, children: [
                ...lib.searchHistory.map((h) => ActionChip(label: Text(h), onPressed: () { _c.text = h; setState(() => _q = h); })),
                ActionChip(avatar: const Icon(Icons.delete_sweep_rounded, size: 16), label: const Text('پاک کردن'), onPressed: lib.clearSearch),
              ]),
            ),
                    Expanded(
            child: _q.isEmpty && _genre.isEmpty && _artist.isEmpty
                ? Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.search_rounded, size: 56, color: AppTheme.gold.withValues(alpha: .5)),
                      const SizedBox(height: 12),
                      const Text('برای جستجو تایپ کنید…'),
                    ]),
                  )
                : results.isEmpty
                    ? const Center(child: Text('نتیجه‌ای یافت نشد.'))
                    : ListView.builder(itemCount: results.length, itemBuilder: (c, i) => SongTile(song: results[i], index: i, queue: results)),
          ),
        ]),
      ),
    );
  }
}