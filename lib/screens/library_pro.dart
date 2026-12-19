import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song.dart';
import '../providers/core.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class LibraryProScreen extends StatefulWidget {
  const LibraryProScreen({super.key});
  @override
  State<LibraryProScreen> createState() => _LibraryProScreenState();
}

class _LibraryProScreenState extends State<LibraryProScreen> {
  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final lib = context.watch<LibraryProvider>();
    final all = catalog.allSongs;
    final favs = lib.favorites;
    final pls = lib.playlists;
    final wide = MediaQuery.of(context).size.width >= 720;

    return AppShell(
      index: 1,
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('کتابخانه'),
            bottom: const TabBar(tabs: [Tab(text: 'آهنگ‌ها'), Tab(text: 'علاقه‌مندی‌ها'), Tab(text: 'پلی‌لیست‌ها')]),
          ),
          body: TabBarView(children: [
            _songGrid(all, all),
            _songGrid(favs, favs),
            ListView(padding: const EdgeInsets.all(16), children: [
              FilledButton.icon(
                onPressed: () => _create(context),
                icon: const Icon(Icons.add),
                label: const Text('ساخت پلی‌لیست جدید'),
              ),
              const SizedBox(height: 12),
              ...pls.map((p) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: .5)),
                    child: ListTile(
                      leading: Container(width: 52, height: 52, decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: const LinearGradient(colors: [AppTheme.teal, AppTheme.gold])), child: const Icon(Icons.queue_music, color: Colors.white)),
                      title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${p.songs.length} آهنگ'),
                      onTap: () => Navigator.pushNamed(context, '/playlist', arguments: p.id),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) async {
                          if (v == 'play') {
                            if (p.songs.isEmpty) return;
                            final player = context.read<PlayerProvider>();
                            await player.playSongs(p.songs, 0, catalog.baseUrl);
                            if (context.mounted) Navigator.pushNamed(context, '/now_playing');
                          } else if (v == 'rename') {
                            final n = await _ask(context, initial: p.name);
                            if (n != null && n.trim().isNotEmpty) lib.renamePlaylist(p.id, n.trim());
                          } else if (v == 'delete') {
                            lib.deletePlaylist(p.id);
                          }
                        },
                        itemBuilder: (c) => const [
                          PopupMenuItem(value: 'play', child: Text('پخش')),
                          PopupMenuItem(value: 'rename', child: Text('تغییر نام')),
                          PopupMenuItem(value: 'delete', child: Text('حذف')),
                        ],
                      ),
                    ),
                  )),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _songGrid(List<Song> songs, List<Song> queue) {
    if (songs.isEmpty) return const Center(child: Text('آهنگی نیست.'));
    final wide = MediaQuery.of(context).size.width >= 720;
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: wide ? 4 : 2, childAspectRatio: 0.78, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemCount: songs.length,
      itemBuilder: (c, i) => _SongCard(song: songs[i], queue: queue, index: i),
    );
  }

  Future<void> _create(BuildContext context) async {
    final n = await _ask(context);
    if (n != null && n.trim().isNotEmpty) {
      final id = context.read<LibraryProvider>().createPlaylist(n.trim());
      if (context.mounted) Navigator.pushNamed(context, '/playlist', arguments: id);
    }
  }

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
}

class _SongCard extends StatelessWidget {
  final Song song; final List<Song> queue; final int index;
  const _SongCard({required this.song, required this.queue, required this.index});

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogProvider>();
    final lib = context.watch<LibraryProvider>();
    final player = context.read<PlayerProvider>();
    final isFav = lib.isFavorite(song.id);
    return GestureDetector(
      onTap: () async {
        await player.playSongs(queue, index, catalog.baseUrl);
        if (context.mounted) Navigator.pushNamed(context, '/now_playing');
      },
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: .5)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Stack(children: [
              Positioned.fill(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(20)), child: CachedNetworkImage(imageUrl: song.absoluteCoverUrl(catalog.baseUrl), fit: BoxFit.cover, placeholder: (c, u) => Container(color: AppTheme.card, child: const Icon(Icons.music_note, color: Colors.white38)), errorWidget: (c, u, e) => Container(color: AppTheme.card, child: const Icon(Icons.music_note, color: Colors.white38))))),
              Positioned(top: 4, left: 4, child: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white, size: 20),
                onSelected: (v) {
                  if (v == 'fav') lib.toggleFavorite(song, autoCache: false, baseUrl: catalog.baseUrl);
                  if (v == 'add') _addToPlaylist(context, song);
                },
                itemBuilder: (c) => const [PopupMenuItem(value: 'add', child: Text('افزودن به پلی‌لیست')), PopupMenuItem(value: 'fav', child: Text('علاقه‌مندی'))],
              )),
              if (isFav) const Positioned(top: 8, right: 8, child: Icon(Icons.favorite, color: Colors.redAccent, size: 18)),
            ]),
          ),
          Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 2),
            Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ])),
        ]),
      ),
    );
  }
}

void _addToPlaylist(BuildContext context, Song song) {
  final lib = context.read<LibraryProvider>();
  showModalBottomSheet(
    context: context,
    builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Padding(padding: EdgeInsets.all(16), child: Text('افزودن به پلی‌لیست', style: TextStyle(fontWeight: FontWeight.w800))),
      ListTile(leading: const Icon(Icons.add), title: const Text('ساخت پلی‌لیست جدید'), onTap: () async {
        Navigator.pop(ctx);
        final c = TextEditingController();
        final n = await showDialog<String>(context: context, builder: (d) => AlertDialog(title: const Text('نام پلی‌لیست'), content: TextField(controller: c, autofocus: true), actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('انصراف')), FilledButton(onPressed: () => Navigator.pop(d, c.text), child: const Text('ساخت'))]));
        c.dispose();
        if (n != null && n.trim().isNotEmpty) { final id = lib.createPlaylist(n.trim()); lib.addToPlaylist(id, song); }
      }),
      ...lib.playlists.map((p) => ListTile(leading: const Icon(Icons.queue_music), title: Text(p.name), subtitle: Text('${p.songs.length} آهنگ'), onTap: () { lib.addToPlaylist(p.id, song); Navigator.pop(ctx); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('به «${p.name}» اضافه شد.'))); })),
    ])),
  );
}

class PlaylistManageScreen extends StatelessWidget {
  final String playlistId;
  const PlaylistManageScreen({super.key, required this.playlistId});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final catalog = context.read<CatalogProvider>();
    final player = context.read<PlayerProvider>();
    final p = lib.playlistById(playlistId);
    if (p == null) return Scaffold(appBar: AppBar(title: const Text('پلی‌لیست')), body: const Center(child: Text('پلی‌لیست یافت نشد.')));
    final songs = p.songs;
    return Scaffold(
      appBar: AppBar(title: Text(p.name), actions: [
        IconButton(icon: const Icon(Icons.add), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SongPickerScreen(playlistId: playlistId)))),
        if (songs.isNotEmpty) IconButton(icon: const Icon(Icons.play_arrow_rounded), onPressed: () async { await player.playSongs(songs, 0, catalog.baseUrl); if (context.mounted) Navigator.pushNamed(context, '/now_playing'); }),
      ]),
      body: songs.isEmpty
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('این پلی‌لیست خالی است.'),
              const SizedBox(height: 12),
              FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SongPickerScreen(playlistId: playlistId))), icon: const Icon(Icons.add), label: const Text('افزودن آهنگ')),
            ]))
          : ListView.builder(itemCount: songs.length, itemBuilder: (c, i) {
              final s = songs[i];
              return Dismissible(
                key: ValueKey(s.id), direction: DismissDirection.endToStart,
                background: Container(color: Colors.red, alignment: Alignment.centerLeft, padding: const EdgeInsets.only(left: 24), child: const Icon(Icons.delete, color: Colors.white)),
                onDismissed: (_) => lib.removeFromPlaylist(playlistId, s.id),
                child: SongTile(song: s, index: i, queue: songs),
              );
            }),
    );
  }
}

class SongPickerScreen extends StatelessWidget {
  final String playlistId;
  const SongPickerScreen({super.key, required this.playlistId});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final catalog = context.watch<CatalogProvider>();
    final p = lib.playlistById(playlistId);
    final all = catalog.allSongs;
    return Scaffold(
      appBar: AppBar(title: const Text('انتخاب آهنگ‌ها')),
      body: ListView.builder(itemCount: all.length, itemBuilder: (c, i) {
        final s = all[i];
        final inList = p?.songs.any((x) => x.id == s.id) ?? false;
        return CheckboxListTile(
          value: inList,
          activeColor: AppTheme.teal,
          secondary: ClipRRect(borderRadius: BorderRadius.circular(8), child: CachedNetworkImage(imageUrl: s.absoluteCoverUrl(catalog.baseUrl), width: 44, height: 44, fit: BoxFit.cover)),
          title: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(s.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
          onChanged: (v) { if (v == true) { lib.addToPlaylist(playlistId, s); } else { lib.removeFromPlaylist(playlistId, s.id); } },
        );
      }),
    );
  }
}