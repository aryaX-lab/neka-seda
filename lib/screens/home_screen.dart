import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/library_provider.dart';
import '../utils/constants.dart';
import '../widgets/cover_image.dart';
import '../widgets/mini_player.dart';
import '../widgets/song_tile.dart';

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
      context.read<CatalogProvider>().loadEverything();
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final lib = context.watch<LibraryProvider>();
    final recent = lib.recentSongs.take(5).toList();
    final favs = lib.favorites.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('نکا صدا'),
        actions: [
          IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => Navigator.pushNamed(context, '/search')),
          IconButton(
              icon: const Icon(Icons.library_music),
              onPressed: () => Navigator.pushNamed(context, '/library')),
          IconButton(
              icon: const Icon(Icons.directions_car),
              onPressed: () => Navigator.pushNamed(context, '/driving')),
          IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => Navigator.pushNamed(context, '/settings')),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => catalog.loadEverything(force: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (catalog.isLoading && catalog.artists.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (catalog.error != null && catalog.artists.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(catalog.error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => catalog.loadEverything(force: true),
                      child: const Text('تلاش مجدد'),
                    ),
                  ],
                ),
              ),
            if (recent.isNotEmpty) ...[
              const Text('اخیراً پخش‌شده',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...recent.asMap().entries.map((e) =>
                  SongTile(song: e.value, index: e.key, queue: recent)),
              const SizedBox(height: 24),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('هنرمندان',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/artists'),
                  child: const Text('مشاهده همه'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 130,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: catalog.artists.length,
                itemBuilder: (context, index) {
                  final artist = catalog.artists[index];
                  return GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/artist_details',
                        arguments: artist.id),
                    child: Container(
                      width: 100,
                      margin: const EdgeInsets.only(left: 12),
                      child: Column(
                        children: [
                          CoverImage(
                              url: artist.absolutePhotoUrl(catalog.baseUrl),
                              size: 84,
                              radius: 42),
                          const SizedBox(height: 8),
                          Text(artist.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            const Text('سبک‌ها',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.genreLabels.entries
                  .map((e) => ActionChip(
                        label: Text(e.value),
                        onPressed: () =>
                            Navigator.pushNamed(context, '/genre', arguments: e.key),
                      ))
                  .toList(),
            ),
            if (favs.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text('علاقه‌مندی‌ها',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...favs.asMap().entries.map((e) =>
                  SongTile(song: e.value, index: e.key, queue: favs)),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}