import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/song.dart';
import '../providers/core.dart';
import '../services/core.dart';
import '../utils/formatters.dart';
import 'cover_image.dart';

// Haptic helper
class Haptics {
  static void light() => HapticFeedback.lightImpact();
  static void medium() => HapticFeedback.mediumImpact();
  static void heavy() => HapticFeedback.heavyImpact();
  static void selection() => HapticFeedback.selectionClick();
  static void success() => HapticFeedback.vibrate();
}

class BrandIcon extends StatelessWidget {
  final String kind;
  final double size;
  final Color color;
  const BrandIcon(this.kind, {super.key, this.size = 22, required this.color});

  @override
  Widget build(BuildContext context) {
    return Icon(
      kind == 'wave' ? Icons.equalizer_rounded : Icons.music_note_rounded,
      color: color,
      size: size,
    );
  }
}

class Visualizer extends StatefulWidget {
  final bool active;
  final Color color;
  final double height;
  final bool waveform;
  const Visualizer({super.key, required this.active, required this.color, this.height = 40, this.waveform = false});
  @override
  State<Visualizer> createState() => _VisualizerState();
}

class _VisualizerState extends State<Visualizer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        child: AnimatedBuilder(
          animation: _c,
          builder: (c, _) {
            return CustomPaint(painter: _VizPainter(_c.value, widget.active, widget.color, widget.waveform), size: Size.infinite);
          },
        ),
      ),
    );
  }
}

class _VizPainter extends CustomPainter {
  final double t;
  final bool active;
  final Color color;
  final bool waveform;
  _VizPainter(this.t, this.active, this.color, this.waveform);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color..style = PaintingStyle.fill..strokeCap = StrokeCap.round;
    const n = 28;
    final w = size.width / n;
    for (var i = 0; i < n; i++) {
      final seed = math.sin(i * 12.9898) * 43758.5453;
      final r = seed - seed.floorToDouble();
      final amp = active ? (0.3 + 0.7 * (0.5 + 0.5 * math.sin(t * 2 * math.pi * (1 + r) + i))) : 0.12;
      final h = size.height * amp;
      if (waveform) {
        final y = size.height / 2 + math.sin(i * .5 + t * 2 * math.pi) * (size.height / 2.4) * (active ? 1 : .2);
        canvas.drawCircle(Offset(i * w + w / 2, y), 1.8, p);
      } else {
        final rect = RRect.fromRectAndRadius(Rect.fromLTWH(i * w + w * .2, (size.height - h) / 2, w * .6, h), Radius.circular(w));
        canvas.drawRRect(rect, p);
      }
    }
  }

  @override
  bool shouldRepaint(_VizPainter o) => o.t != t || o.active != active || o.color != color;
}

class SongTile extends StatelessWidget {
  final Song song;
  final int index;
  final List<Song> queue;
  const SongTile({super.key, required this.song, this.index = 0, this.queue = const []});

  Future<void> _play(BuildContext context) async {
    Haptics.medium();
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

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final catalog = context.read<CatalogProvider>();
    final player = context.watch<PlayerProvider>();
    final st = context.read<SettingsProvider>();
    final isFav = lib.isFavorite(song.id);
    final cur = player.currentSong?.id == song.id;
    final status = CacheManager.instance.statusOf(song.id);
    final s = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22), // گردتر
        color: cur ? s.primary.withValues(alpha: .14) : s.surfaceContainerHighest.withValues(alpha: .4),
        border: cur ? Border.all(color: s.primary.withValues(alpha: .5)) : null,
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        leading: CoverImage(url: song.absoluteCoverUrl(catalog.baseUrl), size: 52, radius: 14),
        title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: cur ? s.primary : null)),
        subtitle: Text('${song.artist} • ${Formatters.duration(song.durationMs)}', maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (status == 'downloading') const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
          if (status == 'cached') Icon(Icons.offline_pin_rounded, size: 20, color: s.tertiary),
          IconButton(
            icon: Icon(isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: isFav ? s.error : null),
            onPressed: () {
              Haptics.selection();
              lib.toggleFavorite(song, autoCache: st.autoCacheFav, baseUrl: catalog.baseUrl);
            },
          ),
        ]),
        onTap: () => _play(context),
      ),
    ).animate().fadeIn(duration: 320.ms).slideY(begin: .05, end: 0, curve: Curves.easeOutBack);
  }
}

// مینی‌پلیر با Glassmorphism
class GlobalMiniPlayer extends StatelessWidget {
  const GlobalMiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final song = player.currentSong;
    if (song == null) return const SizedBox.shrink();
    final catalog = context.read<CatalogProvider>();
    final s = Theme.of(context).colorScheme;
    final dur = player.duration;
    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: .4), blurRadius: 20, offset: const Offset(0, 6)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [s.primaryContainer.withValues(alpha: .85), s.surfaceContainerHighest.withValues(alpha: .7)]),
                border: Border.all(color: Colors.white.withValues(alpha: .15)),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(26),
                  onTap: () {
                    Haptics.medium();
                    Navigator.of(context).pushNamed('/now_playing');
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(children: [
                      CoverImage(url: song.absoluteCoverUrl(catalog.baseUrl), size: 48, radius: 14),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: Colors.white70)),
                          const SizedBox(height: 4),
                          StreamBuilder<Duration>(
                            stream: player.handler.player.positionStream,
                            initialData: player.position,
                            builder: (c, snap) {
                              final maxMs = dur.inMilliseconds <= 0 ? 1 : dur.inMilliseconds;
                              final v = (snap.data ?? Duration.zero).inMilliseconds.clamp(0, maxMs).toDouble() / maxMs;
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(value: v, minHeight: 3, backgroundColor: Colors.black26),
                              );
                            },
                          ),
                        ]),
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_previous_rounded, size: 24),
                        onPressed: () {
                          Haptics.light();
                          player.previous();
                        },
                      ),
                      IconButton(
                        icon: Icon(player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 34),
                        onPressed: () {
                          Haptics.light();
                          player.playPause();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_next_rounded, size: 28),
                        onPressed: () {
                          Haptics.light();
                          player.next();
                        },
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ).animate().slideY(begin: .3, end: 0, curve: Curves.easeOutBack, duration: 380.ms);
  }
}

class AppShell extends StatefulWidget {
  final Widget child;
  final int index;
  const AppShell({super.key, required this.child, required this.index});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const _routes = ['/', '/library', '/search', '/downloads', '/stats'];
  static const _labels = ['خانه', 'کتابخانه', 'جستجو', 'دانلودها', 'آمار'];
  static const _icons = [Icons.home_rounded, Icons.library_music_rounded, Icons.search_rounded, Icons.download_rounded, Icons.insights_rounded];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 720;
    final nav = _labels.asMap().entries.map((e) => NavigationDestination(icon: Icon(_icons[e.key]), label: e.value)).toList();
    final rail = NavigationRail(
      selectedIndex: widget.index,
      onDestinationSelected: (i) {
        Haptics.selection();
        if (i != widget.index) Navigator.of(context).pushReplacementNamed(_routes[i]);
      },
      labelType: NavigationRailLabelType.all,
      destinations: _labels.asMap().entries.map((e) => NavigationRailDestination(icon: Icon(_icons[e.key]), label: Text(e.value))).toList(),
    );
    return Scaffold(
      body: Row(children: [if (wide) rail, Expanded(child: widget.child)]),
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        const GlobalMiniPlayer(),
        if (!wide)
          NavigationBar(
            selectedIndex: widget.index,
            onDestinationSelected: (i) {
              Haptics.selection();
              if (i != widget.index) Navigator.of(context).pushReplacementNamed(_routes[i]);
            },
            destinations: nav,
          ),
      ]),
    );
  }
}

class BlurCover extends StatelessWidget {
  final String url;
  final Widget child;
  const BlurCover({super.key, required this.url, required this.child});
  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      Image.network(url, fit: BoxFit.cover, errorBuilder: (c, e, st) => Container(color: const Color(0xFF0B0F0E))),
      BackdropFilter(
  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
  child: Container(color: Colors.black.withValues(alpha: .55)),
),
      child,
    ]);
  }
}