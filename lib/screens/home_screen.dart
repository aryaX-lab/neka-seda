import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/artist_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/library_provider.dart';
import '../utils/constants.dart';
import '../widgets/cover_image.dart';
import '../widgets/song_tile.dart';
import '../widgets/mini_player.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlaylistProvider>().loadArtists().then((_) {
        context.read<PlaylistProvider>().loadAllArchives();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final pl = context.watch<PlaylistProvider>();
    final lib = context.watch<LibraryProvider>();
    final artists = pl.artists;
    final allSongs = pl.allSongs;

    return Scaffold(
      appBar: AppBar(
        title: const Text('نکا صدا'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () => Navigator.pushNamed(context, '/search')),
          IconButton(icon: const Icon(Icons.directions_car), onPressed: () => Navigator.pushNamed(context, '/driving')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (lib.history.isNotEmpty) ...[
            const Text('اخیراً پخش‌شده', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...allSongs.where((s) => lib.history.contains(s.id)).take(3).map((s) => SongTile(song: s, contextList: allSongs)),
            const SizedBox(height: 24),
          ],
          const Text('هنرمندان', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: artists.length,
              itemBuilder: (context, index) {
                final artist = artists[index];
                return GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/artist_details', arguments: artist.id),
                  child: Container(
                    width: 100,
                    margin: const EdgeInsets.only(left: 12),
                    child: Column(
                      children: [
                        CoverImage(url: artist.absolutePhotoUrl(pl.baseUrl), size: 80),
                        const SizedBox(height: 8),
                        Text(artist.name, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          const Text('سبک‌ها', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.genreLabels.entries.map((e) {
              return ActionChip(
                label: Text(e.value),
                onPressed: () => Navigator.pushNamed(context, '/genre', arguments: e.key),
              );
            }).toList(),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}
