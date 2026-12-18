import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/library_provider.dart';
import '../widgets/song_tile.dart';
import '../models/user_playlist.dart';
import '../models/song.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pl = context.watch<PlaylistProvider>();
    final lib = context.watch<LibraryProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('کتابخانه'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'آهنگ‌ها'),
            Tab(text: 'علاقه‌مندی'),
            Tab(text: 'لیست‌پخش'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _SongsTab(songs: pl.songs),
          _FavoritesTab(lib: lib, pl: pl),
          _PlaylistsTab(lib: lib),
        ],
      ),
    );
  }
}

class _SongsTab extends StatelessWidget {
  final List<Song> songs;
  const _SongsTab({required this.songs});

  @override
  Widget build(BuildContext context) {
    if (songs.isEmpty) {
      return const Center(child: Text('آهنگی موجود نیست.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: songs.length,
      itemBuilder: (_, i) =>
          SongTile(song: songs[i], indexInContext: i, contextList: songs),
    );
  }
}

class _FavoritesTab extends StatelessWidget {
  final LibraryProvider lib;
  final PlaylistProvider pl;
  const _FavoritesTab({required this.lib, required this.pl});

  @override
  Widget build(BuildContext context) {
    final favs = lib.favoriteSongs();
    if (favs.isEmpty) {
      return const Center(child: Text('هنوز آهنگی را علاقه‌مندی نکرده‌اید.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: favs.length,
      itemBuilder: (_, i) =>
          SongTile(song: favs[i], indexInContext: i, contextList: favs),
    );
  }
}

class _PlaylistsTab extends StatelessWidget {
  final LibraryProvider lib;
  const _PlaylistsTab({required this.lib});

  @override
  Widget build(BuildContext context) {
    final lists = lib.playlists;
    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () => _createDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('لیست پخش جدید'),
          ),
        ),
        for (final p in lists)
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.queue_music)),
            title: Text(p.name),
            subtitle: Text('${p.songIds.length} آهنگ'),
            trailing: PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'delete') {
                  await lib.deletePlaylist(p.id);
                } else if (v == 'rename') {
                  await _renameDialog(context, p);
                } else if (v == 'open') {
                  Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => _PlaylistDetail(p)));
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'open', child: Text('باز کردن')),
                PopupMenuItem(value: 'rename', child: Text('تغییر نام')),
                PopupMenuItem(value: 'delete', child: Text('حذف')),
              ],
            ),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => _PlaylistDetail(p)),
            ),
          ),
      ],
    );
  }

  Future<void> _createDialog(BuildContext ctx) async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('لیست پخش جدید'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'نام'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('لغو')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: const Text('ساخت')),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      await lib.createPlaylist(name);
    }
  }

  Future<void> _renameDialog(BuildContext ctx, UserPlaylist p) async {
    final ctrl = TextEditingController(text: p.name);
    final name = await showDialog<String>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('تغییر نام'),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('لغو')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: const Text('ذخیره')),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      await lib.library.renamePlaylist(p.id, name);
    }
  }
}

class _PlaylistDetail extends StatelessWidget {
  final UserPlaylist playlist;
  const _PlaylistDetail(this.playlist);

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final songs = lib.songsOf(playlist);
    return Scaffold(
      appBar: AppBar(title: Text(playlist.name)),
      body: songs.isEmpty
          ? const Center(child: Text('این لیست خالی است.'))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 100),
              itemCount: songs.length,
              itemBuilder: (_, i) => Dismissible(
                key: Key('${playlist.id}-${songs[i].id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) =>
                    lib.removeFromPlaylist(playlist.id, songs[i].id),
                child: SongTile(
                    song: songs[i], indexInContext: i, contextList: songs),
              ),
            ),
    );
  }
}