import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/song.dart';
import '../providers/catalog_provider.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../services/cache_manager.dart';
import '../utils/formatters.dart';
import 'cover_image.dart';

class SongTile extends StatelessWidget {
  final Song song; final int index; final List<Song> queue;
  const SongTile({super.key, required this.song, this.index = 0, this.queue = const []});

  Future<void> _play(BuildContext context) async {
    final catalog = context.read<CatalogProvider>();
    final player = context.read<PlayerProvider>();
    final list = queue.isEmpty ? <Song>[song] : queue;
    final i = queue.isEmpty ? 0 : index;
    await player.playSongs(list, i, catalog.baseUrl);
    if (!context.mounted) return;
    final err = player.takeError();
    if (err != null) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err))); return; }
    Navigator.of(context).pushNamed('/now_playing');
  }

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final catalog = context.read<CatalogProvider>();
    final player = context.watch<PlayerProvider>();
    final isFav = lib.isFavorite(song.id);
    final isCurrent = player.currentSong?.id == song.id;
    final status = CacheManager.instance.statusOf(song.id);
    final s = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: isCurrent ? s.primary.withValues(alpha: 0.12) : s.surfaceContainerHighest.withValues(alpha: 0.4),
        border: isCurrent ? Border.all(color: s.primary.withValues(alpha: 0.5)) : null,
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        leading: CoverImage(url: song.absoluteCoverUrl(catalog.baseUrl), size: 52, radius: 14),
        title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.w700, color: isCurrent ? s.primary : null)),
        subtitle: Text('${song.artist} • ${Formatters.duration(song.durationMs)}',
          maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (status == 'cached') const Icon(Icons.offline_pin, size: 20, color: Colors.greenAccent),
          IconButton(icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
            color: isFav ? Colors.redAccent : null), onPressed: () => lib.toggleFavorite(song)),
        ]),
        onTap: () => _play(context),
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.06, end: 0);
  }
}