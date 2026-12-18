import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song.dart';
import '../providers/catalog_provider.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../services/cache_manager.dart';
import '../utils/formatters.dart';
import 'cover_image.dart';

class SongTile extends StatelessWidget {
  final Song song;
  final int index;
  final List<Song> queue;
  const SongTile({
    super.key,
    required this.song,
    this.index = 0,
    this.queue = const [],
  });

  Future<void> _play(BuildContext context) async {
    final catalog = context.read<CatalogProvider>();
    final player = context.read<PlayerProvider>();
    final list = queue.isEmpty ? <Song>[song] : queue;
    final i = queue.isEmpty ? 0 : index;
    await player.playSongs(list, i, catalog.baseUrl);
    if (!context.mounted) return;
    final err = player.takeError();
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    Navigator.of(context).pushNamed('/now_playing');
  }

  Future<String?> _askName(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('نام پلی‌لیست'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('ساخت'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  void _addToPlaylistSheet(BuildContext context) {
    final lib = context.read<LibraryProvider>();
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('افزودن به پلی‌لیست',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('ساخت پلی‌لیست جدید'),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final name = await _askName(context);
                  if (name != null && name.trim().isNotEmpty) {
                    final id = lib.createPlaylist(name.trim());
                    lib.addToPlaylist(id, song);
                  }
                },
              ),
              ...lib.playlists.map(
                (p) => ListTile(
                  leading: const Icon(Icons.queue_music),
                  title: Text(p.name),
                  subtitle: Text('${p.songs.length} آهنگ'),
                  onTap: () {
                    lib.addToPlaylist(p.id, song);
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('به «${p.name}» اضافه شد.')),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final catalog = context.read<CatalogProvider>();
    final player = context.watch<PlayerProvider>();
    final isFav = lib.isFavorite(song.id);
    final isCurrent = player.currentSong?.id == song.id;
    final unavailable = player.isUnavailable(song.id);
    final cacheStatus = CacheManager.instance.statusOf(song.id);

    return ListTile(
      leading: CoverImage(url: song.absoluteCoverUrl(catalog.baseUrl), size: 52),
      title: Text(
        song.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isCurrent ? Theme.of(context).colorScheme.primary : null,
        ),
      ),
      subtitle: Text(
        '${song.artist} • ${Formatters.duration(song.durationMs)}${unavailable ? ' • در دسترس نیست' : ''}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (cacheStatus == 'downloading')
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          if (cacheStatus == 'cached')
            const Icon(Icons.offline_pin, size: 20, color: Colors.green),
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.redAccent : null,
            ),
            onPressed: () => lib.toggleFavorite(song),
          ),
        ],
      ),
      onTap: () => _play(context),
      onLongPress: () => _addToPlaylistSheet(context),
    );
  }
}