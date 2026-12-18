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
    final duration = player.duration;

    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed('/now_playing'),
        child: SizedBox(
          height: 74,
          child: Column(
            children: [
              StreamBuilder<Duration>(
                stream: player.ready
                    ? player.handler.player.positionStream
                    : const Stream<Duration>.empty(),
                initialData: player.position,
                builder: (context, snap) {
                  final pos = snap.data ?? Duration.zero;
                  final maxMs = duration.inMilliseconds <= 0
                      ? 1
                      : duration.inMilliseconds;
                  final v = pos.inMilliseconds.clamp(0, maxMs).toDouble() / maxMs;
                  return LinearProgressIndicator(
                    value: v,
                    minHeight: 2,
                    backgroundColor: Colors.transparent,
                  );
                },
              ),
              Expanded(
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    CoverImage(
                        url: song.absoluteCoverUrl(catalog.baseUrl), size: 52),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(song.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          Text(song.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              player.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 36,
                            ),
                            onPressed: player.playPause,
                          ),
                          IconButton(
                            icon: const Icon(Icons.skip_next_rounded, size: 30),
                            onPressed: player.next,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}