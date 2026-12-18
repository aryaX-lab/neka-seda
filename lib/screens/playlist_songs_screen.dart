import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../providers/catalog_provider.dart';
import '../widgets/song_tile.dart';

class PlaylistSongsScreen extends StatelessWidget {
  final String playlistId;
  const PlaylistSongsScreen({super.key, required this.playlistId});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final pl = lib.playlistById(playlistId);
    if (pl == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('پلی‌لیست')),
        body: const Center(child: Text('پلی‌لیست یافت نشد.')),
      );
    }
    final songs = pl.songs;
    return Scaffold(
      appBar: AppBar(
        title: Text(pl.name),
        actions: [
          if (songs.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.play_arrow_rounded),
              onPressed: () async {
                final player = context.read<PlayerProvider>();
                final catalog = context.read<CatalogProvider>();
                await player.playSongs(songs, 0, catalog.baseUrl);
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
              itemBuilder: (context, i) {
                final song = songs[i];
                return Dismissible(
                  key: ValueKey(song.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 24),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (_) async {
                    return await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('حذف از پلی‌لیست؟'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('خیر')),
                              FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('بله')),
                            ],
                          ),
                        ) ??
                        false;
                  },
                  onDismissed: (_) =>
                      lib.removeFromPlaylist(playlistId, song.id),
                  child: SongTile(song: song, index: i, queue: songs),
                );
              },
            ),
    );
  }
}