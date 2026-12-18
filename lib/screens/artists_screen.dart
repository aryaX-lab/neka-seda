import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/artist_provider.dart';
import '../providers/playlist_provider.dart';
import '../widgets/cover_image.dart';

class ArtistsScreen extends StatefulWidget {
  const ArtistsScreen({super.key});

  @override
  State<ArtistsScreen> createState() => _ArtistsScreenState();
}

class _ArtistsScreenState extends State<ArtistsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ArtistProvider>().loadArtists();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ArtistProvider>();
    final pl = context.read<PlaylistProvider>();

    if (provider.isLoading && provider.artists.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null && provider.artists.isEmpty) {
      return Center(child: Text(provider.error!));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.artists.length,
      itemBuilder: (context, index) {
        final artist = provider.artists[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            leading: CoverImage(url: artist.absolutePhotoUrl(pl.baseUrl), size: 60),
            title: Text(artist.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, '/artist_details', arguments: artist.id),
          ),
        );
      },
    );
  }
}