import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../widgets/cover_image.dart';

class ArtistsScreen extends StatelessWidget {
  const ArtistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    return Scaffold(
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
                itemBuilder: (context, index) {
                  final artist = catalog.artists[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CoverImage(
                          url: artist.absolutePhotoUrl(catalog.baseUrl),
                          size: 56,
                          radius: 28),
                      title: Text(artist.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 17)),
                      trailing: const Icon(Icons.chevron_left),
                      onTap: () => Navigator.pushNamed(
                          context, '/artist_details',
                          arguments: artist.id),
                    ),
                  );
                },
              ),
      ),
    );
  }
}