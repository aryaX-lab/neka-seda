import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/player_provider.dart';
import '../widgets/cover_image.dart';
import '../widgets/song_tile.dart';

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
        final artist = catalog.artistById(widget.artistId);
        if (artist != null) {
          await catalog.loadArchive(artist);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final artist = catalog.artistById(widget.artistId);
    final archive = catalog.archiveOf(widget.artistId);
    final songs = archive?.songs ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(artist?.name ?? 'هنرمند')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (artist != null)
            Center(
              child: Column(
                children: [
                  CoverImage(
                      url: artist.absolutePhotoUrl(catalog.baseUrl),
                      size: 120,
                      radius: 60),
                  const SizedBox(height: 12),
                  Text(artist.name,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          const SizedBox(height: 16),
          if (songs.isNotEmpty)
            FilledButton.icon(
              onPressed: () async {
                final player = context.read<PlayerProvider>();
                await player.playSongs(songs, 0, catalog.baseUrl);
                if (!context.mounted) return;
                final err = player.takeError();
                if (err != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(err)));
                  return;
                }
                Navigator.pushNamed(context, '/now_playing');
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('پخش همه'),
            ),
          const SizedBox(height: 8),
          if (catalog.isLoading && songs.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (!catalog.isLoading && songs.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('آهنگی یافت نشد.')),
            ),
          ...songs.asMap().entries.map((e) =>
              SongTile(song: e.value, index: e.key, queue: songs)),
        ],
      ),
    );
  }
}