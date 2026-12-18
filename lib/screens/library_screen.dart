import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/library_provider.dart';
import '../widgets/song_tile.dart';
import 'playlist_songs_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  Future<String?> _askName(BuildContext context, {String initial = ''}) async {
    final controller = TextEditingController(text: initial);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('نام پلی‌لیست'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('انصراف')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('تأیید')),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final lib = context.watch<LibraryProvider>();
    final all = catalog.allSongs;
    final favs = lib.favorites;
    final playlists = lib.playlists;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('کتابخانه'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'آهنگ‌ها'),
              Tab(text: 'علاقه‌مندی‌ها'),
              Tab(text: 'پلی‌لیست‌ها'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            all.isEmpty
                ? const Center(child: Text('آهنگی موجود نیست.'))
                : ListView.builder(
                    itemCount: all.length,
                    itemBuilder: (context, i) =>
                        SongTile(song: all[i], index: i, queue: all),
                  ),
            favs.isEmpty
                ? const Center(child: Text('هنوز آهنگی را نشان نکرده‌اید.'))
                : ListView.builder(
                    itemCount: favs.length,
                    itemBuilder: (context, i) =>
                        SongTile(song: favs[i], index: i, queue: favs),
                  ),
            ListView(
              children: [
                ListTile(
                  leading: const Icon(Icons.add),
                  title: const Text('ساخت پلی‌لیست جدید'),
                  onTap: () async {
                    final name = await _askName(context);
                    if (name != null && name.trim().isNotEmpty) {
                      lib.createPlaylist(name.trim());
                    }
                  },
                ),
                ...playlists.map(
                  (p) => ListTile(
                    leading: const Icon(Icons.queue_music),
                    title: Text(p.name),
                    subtitle: Text('${p.songs.length} آهنگ'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => PlaylistSongsScreen(playlistId: p.id)),
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) async {
                        if (v == 'rename') {
                          final name = await _askName(context, initial: p.name);
                          if (name != null && name.trim().isNotEmpty) {
                            lib.renamePlaylist(p.id, name.trim());
                          }
                        } else if (v == 'delete') {
                          lib.deletePlaylist(p.id);
                        }
                      },
                      itemBuilder: (ctx) => const [
                        PopupMenuItem(value: 'rename', child: Text('تغییر نام')),
                        PopupMenuItem(value: 'delete', child: Text('حذف')),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}