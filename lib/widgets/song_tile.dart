import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song.dart';
import '../providers/player_provider.dart';
import '../providers/library_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/settings_provider.dart';
import '../services/cache_manager.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/utils/haptics.dart';
import '../core/icons/app_icons.dart';
import 'cover_image.dart';

class SongTile extends StatelessWidget {
  final Song song;
  final VoidCallback? onTap;
  final bool showRemove;
  final VoidCallback? onRemove;
  const SongTile({super.key, required this.song, this.onTap, this.showRemove=false, this.onRemove});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final cat = context.read<CatalogProvider>();
    final st = context.read<SettingsProvider>();
    final player = context.read<PlayerProvider>();
    context.watch<CacheManager>();
    final fav = lib.isFavorite(song.id);
    final cached = CacheManager.instance.statusOf(song.id) == 'cached';
    final durationMs = player.durationMsOf(song);
    return ListTile(
      onTap: onTap ?? () { Haptics.light(); player.playSongs([song], 0, cat.baseUrl); },
      leading: CoverImage(url: song.absoluteCoverUrl(cat.baseUrl)),
      title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text('${song.artist} • ${FaNum.duration(Duration(milliseconds: durationMs))}', maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (cached) const Padding(padding: EdgeInsets.only(left: 4), child: AppIcon('check', size: 16, color: AppTheme.lagoon)),
        IconButton(icon: AppIcon('heart', size: 20, color: fav ? AppTheme.danger : Colors.white54), onPressed: () { Haptics.favorite(); lib.toggleFavorite(song, autoCache: st.autoCacheFav, baseUrl: cat.baseUrl); }),
        if (showRemove) IconButton(icon: const AppIcon('close', size: 18, color: Colors.white54), onPressed: onRemove)
        else IconButton(icon: const AppIcon('more', size: 18, color: Colors.white54), onPressed: () => _menu(context, lib, player)),
      ]),
    );
  }
  void _menu(BuildContext c, LibraryProvider lib, PlayerProvider player) {
    showModalBottomSheet(context: c, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (x) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      ListTile(leading: const AppIcon('queue', color: AppTheme.amberVivid), title: const Text('افزودن به صف پخش'), onTap: () { player.addToQueue(song); Navigator.pop(x); }),
      ...lib.playlists.map((p) => ListTile(leading: const AppIcon('library', color: AppTheme.lagoon), title: Text('افزودن به ${p.name}'), onTap: () { lib.addToPlaylist(p.id, song); Navigator.pop(x); })),
      const SizedBox(height: 8),
    ])));
  }
}