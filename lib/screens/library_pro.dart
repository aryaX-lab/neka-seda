// lib/screens/library_pro.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/song.dart';
import '../providers/core.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class LibraryProScreen extends StatelessWidget {
  const LibraryProScreen({super.key});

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
            title: Text('کتابخانه', style: GoogleFonts.lalezar(fontSize: 25, color: AppTheme.gold)),
            bottom: const TabBar(tabs: [Tab(text: 'آهنگ‌ها'), Tab(text: 'علاقه‌مندی‌ها'), Tab(text: 'پلی‌لیست‌ها')]),
          ),
          body: TabBarView(children: [
            _SongGrid(songs: all),
            _SongGrid(songs: favs, emptyText: 'هنوز آهنگی را نشان نکرده‌اید.'),
            pls.isEmpty
                ? const _Empty(icon: Icons.queue_music_rounded, text: 'پلی‌لیستی موجود نیست.')
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: pls.length,
                    itemBuilder: (c, i) {
                      final p = pls[i];
                      return Container(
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
                          subtitle: Text('${p.songs.length} آهنگ'),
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
                      );
                    },
                  ),
          ]),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final IconData icon; final String text;
  const _Empty({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 54, color: AppTheme.gold.withValues(alpha: .6)),
          const SizedBox(height: 12),
          Text(text, style: const TextStyle(fontSize: 15)),
        ]),
      );
}

class _SongGrid extends StatelessWidget {
  final List<Song> songs; final String emptyText;
  const _SongGrid({required this.songs, this.emptyText = 'آهنگی نیست.'});

  @override
  Widget build(BuildContext context) {
    if (songs.isEmpty) return _Empty(icon: Icons.music_note_rounded, text: emptyText);
    final w = MediaQuery.of(context).size.width;
    final cols = w >= 1100 ? 6 : (w >= 820 ? 5 : (w >= 600 ? 4 : (w >= 400 ? 3 : 2)));
    return GridView.builder(
      padding: const EdgeInsets.all(14),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, childAspectRatio: .74, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemCount: songs.length,
      itemBuilder: (c, i) => _SongCard(song: songs[i], queue: songs, index: i),
    );
  }
}

class _SongCard extends StatelessWidget {
  final Song song; final List<Song> queue; final int index;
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
                    decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.scrim),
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
      return Scaffold(appBar: AppBar(title: const Text('پلی‌لیست')), body: const _Empty(icon: Icons.queue_music_rounded, text: 'پلی‌لیست یافت نشد.'));
    }
    final songs = p.songs;
    return Scaffold(
      appBar: AppBar(
        title: Text(p.name, style: GoogleFonts.lalezar(fontSize: 23, color: AppTheme.gold)),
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
          ? const _Empty(icon: Icons.music_note_rounded, text: 'این پلی‌لیست خالی است.')
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: songs.length,
              itemBuilder: (c, i) => SongTile(song: songs[i], index: i, queue: songs),
            ),
    );
  }
}