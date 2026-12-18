import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song.dart';
import '../providers/library_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/player_provider.dart';
import '../utils/formatters.dart';
import 'cover_image.dart';

class SongTile extends StatelessWidget {
  final Song song;
  final int indexInContext;
  final List<Song> contextList;
  const SongTile({
    super.key,
    required this.song,
    this.indexInContext = 0,
    this.contextList = const [],
  });

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final pl = context.read<PlaylistProvider>();
    final player = context.read<PlayerProvider>();
    final isFav = lib.isFavorite(song.id);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      leading: CoverImage(url: song.absoluteCoverUrl(pl.baseUrl), size: 52),
      title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('${song.artist} • ${Formatters.duration(song.durationMs)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
      trailing: IconButton(
        icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.redAccent : null),
        onPressed: () => lib.toggleFavorite(song.id),
      ),
      onTap: () {
        final list = contextList.isEmpty ? [song] : contextList;
        player.playList(list, indexInContext, pl.baseUrl);
        Navigator.of(context).pushNamed('/now_playing');
      },
    );
  }
}