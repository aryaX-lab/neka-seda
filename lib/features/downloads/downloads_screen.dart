import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/catalog_provider.dart';
import '../../services/cache_manager.dart';
import '../../widgets/song_tile.dart';
import '../../widgets/empty_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/icons/app_icons.dart';

class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});
  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  final Set<String> _sel = {};
  bool _mode = false;
  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogProvider>();
    final cm = context.watch<CacheManager>();
    final cached = cat.allSongs.where((s) => cm.statusOf(s.id) == 'cached').toList();
    return Scaffold(
      appBar: AppBar(title: const Text('دانلودها'), actions: [
        if (_mode)
          IconButton(icon: const AppIcon('trash', color: AppTheme.danger), onPressed: () async { for (final id in _sel.toList()) { await cm.deleteSong(id); } setState(() => _sel.clear()); })
        else
          IconButton(icon: const AppIcon('check', color: AppTheme.amberVivid), onPressed: () => setState(() => _mode = true)),
        IconButton(icon: const AppIcon('trash', color: AppTheme.amberVivid), onPressed: () async { final msg = ScaffoldMessenger.of(context); await cm.clear(); msg.showSnackBar(const SnackBar(content: Text('همه پاک شد.'))); }),
      ]),
      body: cached.isEmpty
          ? const EmptyState(icon: Icons.download_for_offline_rounded, text: 'هنوز آهنگی دانلود نشده است.')
          : ListView(padding: const EdgeInsets.only(bottom: 170), children: [
              Padding(padding: const EdgeInsets.all(16), child: Text('حجم: ${FaNum.fa((cm.totalSize() / 1048576).toStringAsFixed(1))} مگابایت', style: const TextStyle(color: Colors.white70))),
              ...cached.map((s) => _mode
                  ? ListTile(
                      leading: Checkbox(value: _sel.contains(s.id), onChanged: (v) { setState(() { if (v == true) { _sel.add(s.id); } else { _sel.remove(s.id); } }); }),
                      title: Text(s.title), subtitle: Text(s.artist))
                  : SongTile(song: s, showRemove: true, onRemove: () => cm.deleteSong(s.id))),
            ]),
    );
  }
}