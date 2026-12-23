import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/library_provider.dart';
import '../../providers/player_provider.dart';
import '../../widgets/song_tile.dart';
class PlaylistScreen extends StatelessWidget {
  final String playlistId;
  const PlaylistScreen({super.key, required this.playlistId});
  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final cat = context.watch<CatalogProvider>();
    final p = lib.playlists.firstWhere((e) => e.id == playlistId);
    final songs = cat.allSongs.where((s) => p.songIds.contains(s.id)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(p.name)),
      body: songs.isEmpty ? const Center(child: Text('خالی است.')) : ListView(children: [
        Padding(padding: const EdgeInsets.all(16), child: FilledButton.icon(onPressed: () => context.read<PlayerProvider>().playSongs(songs, 0, cat.baseUrl), icon: const Icon(Icons.play_arrow_rounded), label: const Text('پخش همه'))),
        ...songs.map((s) => SongTile(song: s, onTap: () => context.read<PlayerProvider>().playSongs(songs, songs.indexOf(s), cat.baseUrl))),
      ]),
    );
  }
}