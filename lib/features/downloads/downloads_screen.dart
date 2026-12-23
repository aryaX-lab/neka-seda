import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/catalog_provider.dart';
import '../../services/cache_manager.dart';
import '../../widgets/song_tile.dart';
import '../../widgets/empty_state.dart';
import '../../core/utils/formatters.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogProvider>();
    final cached = cat.allSongs.where((s) => CacheManager.instance.statusOf(s.id) == 'cached').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('دانلودها'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded),
            onPressed: () async {
              final nav = Navigator.of(context);
              final msg = ScaffoldMessenger.of(context);
              await CacheManager.instance.clear();
              msg.showSnackBar(const SnackBar(content: Text('پاک شد.')));
              nav.pushReplacementNamed('/shell');
            },
          ),
        ],
      ),
      body: cached.isEmpty
          ? const EmptyState(icon: Icons.download_for_offline_rounded, text: 'هنوز آهنگی دانلود نشده است.')
          : ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'حجم: ${FaNum.fa((CacheManager.instance.totalSize() / 1048576).toStringAsFixed(1))} مگابایت',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
                ...cached.map((s) => SongTile(song: s)),
              ],
            ),
    );
  }
}