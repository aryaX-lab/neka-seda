import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audio_service/audio_service.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/library_provider.dart';
import '../services/audio_handler.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/cover_image.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final pl = context.read<PlaylistProvider>();
    final lib = context.read<LibraryProvider>();
    final item = player.mediaItem;

    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('در حال پخش')),
        body: const Center(child: Text('آهنگی پخش نمی‌شود.')),
      );
    }

    final song = pl.byId(item.id);
    final coverUrl = song?.absoluteCoverUrl(pl.baseUrl) ?? '';
    final isFav = song != null && lib.isFavorite(song.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('در حال پخش'),
        actions: [
          if (song != null)
            IconButton(
              icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.redAccent : null),
              onPressed: () => lib.toggleFavorite(song.id),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: CoverImage(
                    url: coverUrl,
                    size: 320,
                    radius: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              item.title ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(
              '${item.artist ?? ''} • ${AppConstants.genreLabel(item.album ?? '')}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            _SeekBar(player: player),
            const SizedBox(height: 12),
            _ControlsRow(player: player),
            const SizedBox(height: 16),
            _SpeedRow(player: player),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _SeekBar extends StatelessWidget {
  final PlayerProvider player;
  const _SeekBar({required this.player});

  @override
  Widget build(BuildContext context) {
    final dur = player.duration ?? Duration.zero;
    return StreamBuilder<Duration>(
      stream: player.handler.positionStream,
      builder: (_, snap) {
        final pos = snap.data ?? Duration.zero;
        final maxMs = dur.inMilliseconds == 0 ? 1 : dur.inMilliseconds;
        return Column(
          children: [
            Slider(
              value: (pos.inMilliseconds).clamp(0, maxMs).toDouble(),
              max: maxMs.toDouble(),
              onChanged: (v) =>
                  player.seek(Duration(milliseconds: v.round())),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(Formatters.duration(pos.inMilliseconds)),
                  Text(Formatters.duration(dur.inMilliseconds)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ControlsRow extends StatelessWidget {
  final PlayerProvider player;
  const _ControlsRow({required this.player});

  IconData _repeatIcon() {
    switch (player.repeatMode) {
      case PlayerRepeatMode.none:
        return Icons.repeat;
      case PlayerRepeatMode.all:
        return Icons.repeat_on;
      case PlayerRepeatMode.one:
        return Icons.repeat_one_on;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          tooltip: 'پخش تصادفی',
          iconSize: 28,
          icon: Icon(Icons.shuffle,
              color: player.shuffle ? Theme.of(context).colorScheme.primary : null),
          onPressed: () => player.toggleShuffle(),
        ),
        IconButton(
          iconSize: 40,
          icon: const Icon(Icons.skip_previous_rounded),
          onPressed: () => player.previous(),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(72, 72),
            shape: const CircleBorder(),
          ),
          onPressed: () => player.playPause(),
          child: Icon(
            player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            size: 36,
          ),
        ),
        IconButton(
          iconSize: 40,
          icon: const Icon(Icons.skip_next_rounded),
          onPressed: () => player.next(),
        ),
        IconButton(
          tooltip: 'تکرار',
          iconSize: 28,
          icon: Icon(_repeatIcon(),
              color: player.repeatMode != PlayerRepeatMode.none
                  ? Theme.of(context).colorScheme.primary
                  : null),
          onPressed: () => player.cycleRepeat(),
        ),
      ],
    );
  }
}

class _SpeedRow extends StatelessWidget {
  final PlayerProvider player;
  const _SpeedRow({required this.player});

  static const speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      alignment: WrapAlignment.center,
      children: [
        const Text('سرعت:', style: TextStyle(fontWeight: FontWeight.w600)),
        for (final s in speeds)
          ChoiceChip(
            label: Text('${s}x'),
            selected: (player.speed - s).abs() < 0.01,
            onSelected: (_) => player.setSpeed(s),
          ),
      ],
    );
  }
}