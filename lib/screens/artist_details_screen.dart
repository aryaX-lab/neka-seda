import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/artist_provider.dart';
import '../providers/playlist_provider.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ArtistProvider>().loadArchive(widget.artistId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ArtistProvider>();
    
    if (provider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (provider.error != null) {
      return Scaffold(body: Center(child: Text(provider.error!)));
    }

    final archive = provider.currentArchive;
    if (archive == null || archive.songs.isEmpty) {
      return const Scaffold(body: Center(child: Text('آهنگی یافت نشد.')));
    }

    final pl = context.read<PlaylistProvider>();
    final songs = archive.songs;

    return Scaffold(
      appBar: AppBar(title: Text(songs.first.artist)),
      body: ListView.builder(
        itemCount: songs.length,
        itemBuilder: (context, index) => SongTile(
          song: songs[index],
          indexInContext: index,
          contextList: songs,
        ),
      ),
    );
  }
}