import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../services/audio_handler.dart';
import '../services/cache_manager.dart';
import '../utils/formatters.dart';
import '../widgets/cover_image.dart';

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final lib = context.watch<LibraryProvider>();
    final catalog = context.read<CatalogProvider>();
    final song = player.currentSong;

    if (song == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('در حال پخش')),
        body: const Center(child: Text('آهنگی انتخاب نشده است.')),
      );
    }

    final isFav = lib.isFavorite(song.id);
    final status = CacheManager.instance.statusOf(song.id);
    final downloading = _busy || status == 'downloading';
    final cached = status == 'cached';
    final coverSize = MediaQuery.of(context).size.width - 64;

    IconData repeatIcon;
    Color? repeatColor;
    if (player.repeatMode == AppRepeatMode.one) {
      repeatIcon = Icons.repeat_one_on;
      repeatColor = Theme.of(context).colorScheme.primary;
    } else if (player.repeatMode == AppRepeatMode.all) {
      repeatIcon = Icons.repeat_on;
      repeatColor = Theme.of(context).colorScheme.primary;
    } else {
      repeatIcon = Icons.repeat;
      repeatColor = null;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('در حال پخش')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        children: [
          Center(
            child: CoverImage(
                url: song.absoluteCoverUrl(catalog.baseUrl),
                size: coverSize,
                radius: 16),
          ),
          const SizedBox(height: 24),
          Text(song.title,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(song.artist,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 16),
          StreamBuilder<Duration>(
            stream: player.handler.player.positionStream,
            initialData: player.position,
            builder: (context, snap) {
              final pos = snap.data ?? Duration.zero;
              final dur = player.duration;
              final maxMs =
                  dur.inMilliseconds <= 0 ? 1 : dur.inMilliseconds;
              final value =
                  pos.inMilliseconds.clamp(0, maxMs).toDouble();
              return Column(
                children: [
                  Slider(
                    value: value,
                    max: maxMs.toDouble(),
                    onChanged: (v) =>
                        player.seek(Duration(milliseconds: v.round())),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(Formatters.dur(pos)),
                      Text(Formatters.dur(dur)),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: Icon(Icons.shuffle,
                      color: player.shuffle
                          ? Theme.of(context).colorScheme.primary
                          : null),
                  onPressed: player.toggleShuffle,
                ),
                IconButton(
                  iconSize: 44,
                  icon: const Icon(Icons.skip_previous_rounded),
                  onPressed: player.previous,
                ),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  child: player.isBuffering
                      ? const Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 3),
                        )
                      : IconButton(
                          iconSize: 44,
                          color: Colors.white,
                          icon: Icon(player.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded),
                          onPressed: player.playPause,
                        ),
                ),
                IconButton(
                  iconSize: 44,
                  icon: const Icon(Icons.skip_next_rounded),
                  onPressed: player.next,
                ),
                IconButton(
                  icon: Icon(repeatIcon, color: repeatColor),
                  onPressed: player.cycleRepeat,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.redAccent : null,
                ),
                onPressed: () => lib.toggleFavorite(song),
              ),
              PopupMenuButton<double>(
                initialValue: player.speed,
                onSelected: player.setSpeed,
                itemBuilder: (ctx) => const [
                  PopupMenuItem(value: 0.5, child: Text('سرعت 0.5×')),
                  PopupMenuItem(value: 0.75, child: Text('سرعت 0.75×')),
                  PopupMenuItem(value: 1.0, child: Text('سرعت 1×')),
                  PopupMenuItem(value: 1.25, child: Text('سرعت 1.25×')),
                  PopupMenuItem(value: 1.5, child: Text('سرعت 1.5×')),
                  PopupMenuItem(value: 2.0, child: Text('سرعت 2×')),
                ],
                child: Chip(label: Text('سرعت ${player.speed}×')),
              ),
              TextButton.icon(
                onPressed: downloading
                    ? null
                    : () async {
                        final messenger = ScaffoldMessenger.of(context);
                        if (cached) {
                          await CacheManager.instance.deleteSong(song.id);
                          if (!mounted) return;
                          setState(() {});
                          messenger.showSnackBar(const SnackBar(
                              content: Text('از حافظه پنهان حذف شد.')));
                        } else {
                          setState(() => _busy = true);
                          final ok = await CacheManager.instance
                              .download(song, catalog.baseUrl);
                          if (!mounted) return;
                          setState(() => _busy = false);
                          messenger.showSnackBar(SnackBar(
                              content: Text(ok
                                  ? 'دانلود کامل شد.'
                                  : 'دانلود ناموفق بود.')));
                        }
                      },
                icon: Icon(cached
                    ? Icons.offline_pin
                    : Icons.download_for_offline_outlined),
                label: Text(downloading
                    ? 'در حال دانلود…'
                    : cached
                        ? 'حذف دانلود'
                        : 'دانلود آفلاین'),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}