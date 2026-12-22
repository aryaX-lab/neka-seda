import '../utils/formatters.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song.dart';
import '../providers/core.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class LibraryProScreen extends StatelessWidget {
  const LibraryProScreen({super.key});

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
            title: Text('کتابخانه', style: TextStyle(fontFamily: 'Lalezar', fontSize: 25, color: AppTheme.gold)),
            bottom: const TabBar(tabs: [Tab(text: 'آهنگ‌ها'), Tab(text: 'علاقه‌مندی‌ها'), Tab(text: 'پلی‌لیست‌ها')]),
          ),
          body: TabBarView(children: [
            _SongGrid(songs: all),
            _SongGrid(songs: favs, emptyText: 'هنوز آهنگی را نشان نکرده‌اید.'),
            ListView(padding: const EdgeInsets.all(16), children: [
              FilledButton.icon(
                onPressed: () async {
                  final n = await _ask(context);
                  if (n != null && n.trim().isNotEmpty) {
                    final id = lib.createPlaylist(n.trim());
                    if (context.mounted) Navigator.pushNamed(context, '/playlist', arguments: id);
                  }
                },
                icon: const Icon(Icons.add_rounded),
                label: const Text('ساخت پلی‌لیست جدید'),
              ),
              const SizedBox(height: 14),
              if (pls.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.playlist_play_rounded, size: 54, color: AppTheme.gold),
                      SizedBox(height: 12),
                      Text('پلی‌لیستی موجود نیست.'),
                    ]),
                  ),
                )
              else
                ...pls.map((p) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), color: AppTheme.card),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        leading: Container(
                          width: 54, height: 54,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: const LinearGradient(colors: [AppTheme.teal, AppTheme.gold])),
                          child: const Icon(Icons.queue_music_rounded, color: Colors.white),
                        ),
                        title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('${FaNum.count(p.songs.length)} آهنگ'),
                        trailing: IconButton(
                          icon: const Icon(Icons.play_circle_fill_rounded, size: 34, color: AppTheme.gold),
                          onPressed: p.songs.isEmpty
                              ? null
                              : () async {
                                  final nav = Navigator.of(context);
                                  final player = context.read<PlayerProvider>();
                                  await player.playSongs(p.songs, 0, catalog.baseUrl);
                                  nav.pushNamed('/now_playing');
                                },
                        ),
                        onTap: () => Navigator.pushNamed(context, '/playlist', arguments: p.id),
                      ),
                    )),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _SongGrid extends StatelessWidget {
  final List<Song> songs;
  final String emptyText;
  const _SongGrid({required this.songs, this.emptyText = 'آهنگی نیست.'});

  @override
  Widget build(BuildContext context) {
    if (songs.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.music_note_rounded, size: 54, color: AppTheme.gold.withValues(alpha: .6)),
          const SizedBox(height: 12),
          Text(emptyText),
        ]),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(14),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        childAspectRatio: .76,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: songs.length,
      itemBuilder: (c, i) => _SongCard(song: songs[i], queue: songs, index: i),
    );
  }
}

class _SongCard extends StatelessWidget {
  final Song song;
  final List<Song> queue;
  final int index;
  const _SongCard({required this.song, required this.queue, required this.index});

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogProvider>();
    final lib = context.watch<LibraryProvider>();
    final isFav = lib.isFavorite(song.id);
    return GestureDetector(
      onTap: () async {
        final nav = Navigator.of(context);
        final player = context.read<PlayerProvider>();
        await player.playSongs(queue, index, catalog.baseUrl);
        nav.pushNamed('/now_playing');
      },
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: AppTheme.card),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Stack(children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: CachedNetworkImage(
                    imageUrl: song.absoluteCoverUrl(catalog.baseUrl),
                    fit: BoxFit.cover,
                    memCacheWidth: 420,
                    placeholder: (c, u) => Container(color: AppTheme.surface, child: const Icon(Icons.music_note_rounded, color: Colors.white24)),
                    errorWidget: (c, u, e) => Container(color: AppTheme.surface, child: const Icon(Icons.music_note_rounded, color: Colors.white24)),
                  ),
                ),
              ),
              Positioned(
                top: 6, right: 6,
                child: GestureDetector(
                  onTap: () => lib.toggleFavorite(song, autoCache: false, baseUrl: catalog.baseUrl),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.scrim),
                    child: Icon(isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 17, color: isFav ? AppTheme.danger : Colors.white),
                  ),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              const SizedBox(height: 2),
              Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AppTheme.cream)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class PlaylistManageScreen extends StatelessWidget {
  final String playlistId;
  const PlaylistManageScreen({super.key, required this.playlistId});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final catalog = context.read<CatalogProvider>();
    final p = lib.playlistById(playlistId);
    if (p == null) {
      return Scaffold(appBar: AppBar(title: const Text('پلی‌لیست')), body: const Center(child: Text('پلی‌لیست یافت نشد.')));
    }
    final songs = p.songs;
    return Scaffold(
      appBar: AppBar(
        title: Text(p.name, style: TextStyle(fontFamily: 'Lalezar', fontSize: 23, color: AppTheme.gold)),
        actions: [
          if (songs.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.play_arrow_rounded, size: 30),
              onPressed: () async {
                final nav = Navigator.of(context);
                final player = context.read<PlayerProvider>();
                await player.playSongs(songs, 0, catalog.baseUrl);
                nav.pushNamed('/now_playing');
              },
            ),
        ],
      ),
      body: songs.isEmpty
          ? const Center(child: Text('این پلی‌لیست خالی است.'))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: songs.length,
              itemBuilder: (c, i) => SongTile(song: songs[i], index: i, queue: songs),
            ),
    );
  }
}