import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../utils/constants.dart';
import '../widgets/song_tile.dart';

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
              itemBuilder: (context, index) => SongTile(
                song: songs[index],
                index: index,
                queue: songs,
              ),
            ),
    );
  }
}