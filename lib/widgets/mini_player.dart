import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/player_provider.dart';
import 'cover_image.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});
  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final song = player.currentSong;
    if (song == null) return const SizedBox.shrink();
    final catalog = context.read<CatalogProvider>();
    final s = Theme.of(context).colorScheme;
    final dur = player.duration;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(colors: [s.primaryContainer, s.surfaceContainerHighest]),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => Navigator.of(context).pushNamed('/now_playing'),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              CoverImage(url: song.absoluteCoverUrl(catalog.baseUrl), size: 50, radius: 14),
              const SizedBox(width: 12),
              Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                StreamBuilder<Duration>(
                  stream: player.handler.player.positionStream, initialData: player.position,
                  builder: (c, snap) {
                    final maxMs = dur.inMilliseconds <= 0 ? 1 : dur.inMilliseconds;
                    final v = (snap.data ?? Duration.zero).inMilliseconds.clamp(0, maxMs).toDouble() / maxMs;
                    return ClipRRect(borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(value: v, minHeight: 3, backgroundColor: Colors.black26));
                  }),
              ])),
              IconButton(icon: Icon(player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 34),
                onPressed: player.playPause),
              IconButton(icon: const Icon(Icons.skip_next_rounded, size: 28), onPressed: player.next),
            ]),
          ),
        ),
      ),
    );
  }
}