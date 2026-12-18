import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/core.dart';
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
      if (player.currentSong == null) {
        await player.resume(catalog.allSongs);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final lib = context.watch<LibraryProvider>();
    final player = context.watch<PlayerProvider>();
    final s = Theme.of(context).colorScheme;
    final recent = lib.recentSongs.take(6).toList();

    return AppShell(
      index: 0,
      child: RefreshIndicator(
        onRefresh: () => catalog.loadEverything(force: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            AppBar(
              title: const Text('نکا صدا'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_rounded),
                  onPressed: () => Navigator.pushNamed(context, '/notifications'),
                ),
                IconButton(
                  icon: const Icon(Icons.directions_car_rounded),
                  onPressed: () => Navigator.pushNamed(context, '/driving'),
                ),
                IconButton(
                  icon: const Icon(Icons.settings_rounded),
                  onPressed: () => Navigator.pushNamed(context, '/settings'),
                ),
              ],
            ),
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: AppTheme.hero(s),
              ),
              child: Row(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset('assets/icon.png', width: 64, height: 64),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text(
                      'به نکا صدا خوش آمدید',
                      style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      player.currentSong != null
                          ? 'در حال پخش: ${player.currentSong!.title}'
                          : 'موسیقی مازنی، هر جا که هستی',
                      style: const TextStyle(color: Colors.white70),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ]),
                ),
              ]),
            ),
            if (catalog.error != null && catalog.artists.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  Text(catalog.error!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => catalog.loadEverything(force: true),
                    child: const Text('تلاش مجدد'),
                  ),
                ]),
              ),
            _header(
              'هنرمندان',
              onAll: () => Navigator.pushNamed(context, '/artists'),
            ),
            SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: catalog.artists.length,
                itemBuilder: (c, i) {
                  final a = catalog.artists[i];
                  return GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/artist_details', arguments: a.id),
                    child: Container(
                      width: 104,
                      margin: const EdgeInsets.only(left: 14),
                      child: Column(children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.gold, width: 2),
                          ),
                          child: CoverImage(url: a.absolutePhotoUrl(catalog.baseUrl), size: 88, radius: 44),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          a.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ]),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            _header('سبک‌ها'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.genreLabels.entries
                    .map((e) => ActionChip(
                          avatar: const BrandIcon('note', size: 16, color: AppTheme.gold),
                          label: Text(e.value),
                          onPressed: () => Navigator.pushNamed(context, '/genre', arguments: e.key),
                        ))
                    .toList(),
              ),
            ),
            if (recent.isNotEmpty) ...[
              const SizedBox(height: 20),
              _header('اخیراً پخش‌شده'),
              ...recent.asMap().entries.map((e) => SongTile(song: e.value, index: e.key, queue: recent)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _header(String t, {VoidCallback? onAll}) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(t, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          if (onAll != null) TextButton(onPressed: onAll, child: const Text('مشاهده همه')),
        ]),
      );
}

class ArtistsScreen extends StatelessWidget {
  const ArtistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    return AppShell(
      index: 0,
      child: Scaffold(
        appBar: AppBar(title: const Text('هنرمندان')),
        body: RefreshIndicator(
          onRefresh: () => catalog.loadIndex(force: true),
          child: catalog.artists.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: catalog.isLoading
                            ? const CircularProgressIndicator()
                            : const Text('هنرمندی یافت نشد.'),
                      ),
                    ),
                  ],
                )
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
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () => Navigator.pushNamed(context, '/artist_details', arguments: a.id),
                      ),
                    );
                  },
                ),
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
      appBar: AppBar(title: Text(a?.name ?? 'هنرمند')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (a != null)
          Center(
            child: Column(children: [
              CoverImage(url: a.absolutePhotoUrl(catalog.baseUrl), size: 120, radius: 60),
              const SizedBox(height: 12),
              Text(a.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ]),
          ),
        const SizedBox(height: 16),
        if (songs.isNotEmpty)
          FilledButton.icon(
            onPressed: () async {
              final player = context.read<PlayerProvider>();
              await player.playSongs(songs, 0, catalog.baseUrl);
              if (!context.mounted) return;
              Navigator.pushNamed(context, '/now_playing');
            },
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('پخش همه'),
          ),
        const SizedBox(height: 8),
        if (catalog.isLoading && songs.isEmpty)
          const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
        if (!catalog.isLoading && songs.isEmpty)
          const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('آهنگی یافت نشد.'))),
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
      appBar: AppBar(title: Text('سبک: $label')),
      body: songs.isEmpty
          ? const Center(child: Text('آهنگی در این سبک موجود نیست.'))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: songs.length,
              itemBuilder: (c, i) => SongTile(song: songs[i], index: i, queue: songs),
            ),
    );
  }
}

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  Future<String?> _ask(BuildContext context, {String initial = ''}) async {
    final c = TextEditingController(text: initial);
    final r = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('نام پلی‌لیست'),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('انصراف')),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: const Text('تأیید')),
        ],
      ),
    );
    c.dispose();
    return r;
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final lib = context.watch<LibraryProvider>();
    final all = catalog.allSongs;
    final favs = lib.favorites;
    final pls = lib.playlists;

    return AppShell(
      index: 1,
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('کتابخانه'),
            bottom: const TabBar(tabs: [
              Tab(text: 'آهنگ‌ها'),
              Tab(text: 'علاقه‌مندی‌ها'),
              Tab(text: 'پلی‌لیست‌ها'),
            ]),
          ),
          body: TabBarView(children: [
            all.isEmpty
                ? const Center(child: Text('آهنگی موجود نیست.'))
                : ListView.builder(
                    itemCount: all.length,
                    itemBuilder: (c, i) => SongTile(song: all[i], index: i, queue: all),
                  ),
            favs.isEmpty
                ? const Center(child: Text('هنوز آهنگی را نشان نکرده‌اید.'))
                : ListView.builder(
                    itemCount: favs.length,
                    itemBuilder: (c, i) => SongTile(song: favs[i], index: i, queue: favs),
                  ),
            ListView(children: [
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('ساخت پلی‌لیست جدید'),
                onTap: () async {
                  final n = await _ask(context);
                  if (n != null && n.trim().isNotEmpty) lib.createPlaylist(n.trim());
                },
              ),
              ...pls.map(
                (p) => ListTile(
                  leading: const Icon(Icons.queue_music),
                  title: Text(p.name),
                  subtitle: Text('${p.songs.length} آهنگ'),
                  onTap: () => Navigator.pushNamed(context, '/playlist', arguments: p.id),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) async {
                      if (v == 'rename') {
                        final n = await _ask(context, initial: p.name);
                        if (n != null && n.trim().isNotEmpty) lib.renamePlaylist(p.id, n.trim());
                      } else if (v == 'delete') {
                        lib.deletePlaylist(p.id);
                      }
                    },
                    itemBuilder: (c) => const [
                      PopupMenuItem(value: 'rename', child: Text('تغییر نام')),
                      PopupMenuItem(value: 'delete', child: Text('حذف')),
                    ],
                  ),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

class PlaylistSongsScreen extends StatelessWidget {
  final String playlistId;
  const PlaylistSongsScreen({super.key, required this.playlistId});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final playlist = lib.playlistById(playlistId);
    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('پلی‌لیست')),
        body: const Center(child: Text('پلی‌لیست یافت نشد.')),
      );
    }
    final songs = playlist.songs;

    return Scaffold(
      appBar: AppBar(
        title: Text(playlist.name),
        actions: [
          if (songs.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.play_arrow_rounded),
              onPressed: () async {
                final p = context.read<PlayerProvider>();
                final catalog = context.read<CatalogProvider>();
                await p.playSongs(songs, 0, catalog.baseUrl);
                if (!context.mounted) return;
                Navigator.pushNamed(context, '/now_playing');
              },
            ),
        ],
      ),
      body: songs.isEmpty
          ? const Center(child: Text('این پلی‌لیست خالی است.'))
          : ListView.builder(
              itemCount: songs.length,
              itemBuilder: (c, i) {
                final s = songs[i];
                return Dismissible(
                  key: ValueKey(s.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 24),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => lib.removeFromPlaylist(playlistId, s.id),
                  child: SongTile(song: s, index: i, queue: songs),
                );
              },
            ),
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
        appBar: AppBar(title: const Text('جستجو')),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _c,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'جستجوی آهنگ یا هنرمند\u2026',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                suffixIcon: _q.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _c.clear();
                          setState(() => _q = '');
                        },
                      ),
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
                  items: [
                    const DropdownMenuItem(value: '', child: Text('همه سبک‌ها')),
                    ...AppConstants.genreLabels.entries.map(
                      (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ),
                  ],
                  onChanged: (v) => setState(() => _genre = v ?? ''),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _artist.isEmpty ? null : _artist,
                  hint: const Text('هنرمند'),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('همه هنرمندان')),
                    ...catalog.artists.map(
                      (a) => DropdownMenuItem(value: a.name, child: Text(a.name)),
                    ),
                  ],
                  onChanged: (v) => setState(() => _artist = v ?? ''),
                ),
              ),
            ]),
          ),
          if (lib.searchHistory.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ...lib.searchHistory.map(
                    (h) => ActionChip(
                      label: Text(h),
                      onPressed: () {
                        _c.text = h;
                        setState(() => _q = h);
                      },
                    ),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.delete_sweep, size: 16),
                    label: const Text('پاک کردن'),
                    onPressed: lib.clearSearch,
                  ),
                ],
              ),
            ),
          Expanded(
            child: results.isEmpty
                ? const Center(child: Text('نتیجه‌ای یافت نشد.'))
                : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (c, i) => SongTile(song: results[i], index: i, queue: results),
                  ),
          ),
        ]),
      ),
    );
  }
}