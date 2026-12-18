import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../services/audio_handler.dart';
import '../services/cache_manager.dart';
import '../utils/formatters.dart';
import '../widgets/cover_image.dart';

const List<PopupMenuItem<double>> _speedItems = [
  PopupMenuItem(value: 0.5, child: Text('0.5×')),
  PopupMenuItem(value: 0.75, child: Text('0.75×')),
  PopupMenuItem(value: 1.0, child: Text('1×')),
  PopupMenuItem(value: 1.25, child: Text('1.25×')),
  PopupMenuItem(value: 1.5, child: Text('1.5×')),
  PopupMenuItem(value: 2.0, child: Text('2×')),
];

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});
  @override State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  bool _busy = false;
  Color? _accent;
  String? _paletteUrl;

  Future<void> _loadPalette(String url) async {
    _paletteUrl = url;
    try {
      final p = await PaletteGenerator.fromImageProvider(NetworkImage(url), maximumColorCount: 8);
      if (mounted && _paletteUrl == url) {
        setState(() => _accent = p.dominantColor?.color ?? p.vibrantColor?.color);
      }
    } catch (_) {}
  }

  void _queueSheet(BuildContext context) {
    final player = context.read<PlayerProvider>();
    showModalBottomSheet(context: context, builder: (ctx) {
      final q = player.queue;
      return SafeArea(child: ListView.builder(itemCount: q.length, itemBuilder: (c, i) {
        final s = q[i]; final cur = player.currentSong?.id == s.id;
        return ListTile(
          leading: Icon(cur ? Icons.play_arrow : Icons.music_note),
          title: Text(s.title, style: TextStyle(fontWeight: cur ? FontWeight.w800 : null)),
          subtitle: Text(s.artist),
          onTap: () { player.playAt(i); Navigator.pop(ctx); });
      }));
    });
  }

  void _sleepSheet(BuildContext context) {
    final player = context.read<PlayerProvider>();
    showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Padding(padding: EdgeInsets.all(16), child: Text('تایمر خواب', style: TextStyle(fontWeight: FontWeight.w800))),
      ListTile(leading: const Icon(Icons.bedtime), title: const Text('۱۰ دقیقه'), onTap: () { player.setSleepTimer(10); Navigator.pop(ctx); }),
      ListTile(leading: const Icon(Icons.bedtime), title: const Text('۲۰ دقیقه'), onTap: () { player.setSleepTimer(20); Navigator.pop(ctx); }),
      ListTile(leading: const Icon(Icons.bedtime), title: const Text('۳۰ دقیقه'), onTap: () { player.setSleepTimer(30); Navigator.pop(ctx); }),
      ListTile(leading: const Icon(Icons.bedtime), title: const Text('۴۵ دقیقه'), onTap: () { player.setSleepTimer(45); Navigator.pop(ctx); }),
      ListTile(leading: const Icon(Icons.bedtime), title: const Text('۶۰ دقیقه'), onTap: () { player.setSleepTimer(60); Navigator.pop(ctx); }),
      if (player.sleepUntil != null)
        ListTile(leading: const Icon(Icons.cancel), title: const Text('لغو تایمر'), onTap: () { player.cancelSleepTimer(); Navigator.pop(ctx); }),
    ])));
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final lib = context.watch<LibraryProvider>();
    final catalog = context.read<CatalogProvider>();
    final song = player.currentSong;
    if (song == null) {
      return Scaffold(appBar: AppBar(title: const Text('در حال پخش')),
        body: const Center(child: Text('آهنگی انتخاب نشده است.')));
    }

    final url = song.absoluteCoverUrl(catalog.baseUrl);
    if (_paletteUrl != url) { _loadPalette(url); }
    final accent = _accent ?? Theme.of(context).colorScheme.primary;
    final isFav = lib.isFavorite(song.id);
    final status = CacheManager.instance.statusOf(song.id);
    final downloading = _busy || status == 'downloading';
    final cached = status == 'cached';
    final coverSize = MediaQuery.of(context).size.width - 80;

    IconData repIcon; Color? repColor;
    if (player.repeatMode == AppRepeatMode.one) { repIcon = Icons.repeat_one_on; repColor = accent; }
    else if (player.repeatMode == AppRepeatMode.all) { repIcon = Icons.repeat_on; repColor = accent; }
    else { repIcon = Icons.repeat; repColor = null; }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('در حال پخش'), actions: [
        IconButton(icon: const Icon(Icons.queue_music), onPressed: () => _queueSheet(context)),
        IconButton(icon: Icon(Icons.bedtime, color: player.sleepUntil != null ? accent : null), onPressed: () => _sleepSheet(context)),
      ]),
      body: Container(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color.lerp(accent, Colors.black, 0.5)!, Colors.black])),
        child: SafeArea(child: ListView(padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8), children: [
          Center(child: CoverImage(url: url, size: coverSize, radius: 28))
            .animate().scale(duration: 450.ms, curve: Curves.easeOutBack),
          const SizedBox(height: 28),
          Text(song.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 6),
          Text(song.artist, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 20),
          StreamBuilder<Duration>(stream: player.handler.player.positionStream, initialData: player.position,
            builder: (c, snap) {
              final pos = snap.data ?? Duration.zero; final dur = player.duration;
              final maxMs = dur.inMilliseconds <= 0 ? 1 : dur.inMilliseconds;
              return Column(children: [
                SliderTheme(data: SliderTheme.of(context).copyWith(activeTrackColor: accent, thumbColor: Colors.white),
                  child: Slider(value: pos.inMilliseconds.clamp(0, maxMs).toDouble(), max: maxMs.toDouble(),
                    onChanged: (v) => player.seek(Duration(milliseconds: v.round())))),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(Formatters.dur(pos), style: const TextStyle(color: Colors.white70)),
                  Text(Formatters.dur(dur), style: const TextStyle(color: Colors.white70)),
                ]),
              ]);
            }),
          const SizedBox(height: 12),
          Directionality(textDirection: TextDirection.ltr, child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            IconButton(icon: Icon(Icons.shuffle, color: player.shuffle ? accent : Colors.white70), onPressed: player.toggleShuffle),
            IconButton(iconSize: 42, color: Colors.white, icon: const Icon(Icons.skip_previous_rounded), onPressed: player.previous),
            Container(width: 78, height: 78,
              decoration: BoxDecoration(shape: BoxShape.circle, color: accent,
                boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.5), blurRadius: 24, offset: const Offset(0, 6))]),
              child: player.isBuffering
                ? const Padding(padding: EdgeInsets.all(22), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                : IconButton(iconSize: 44, color: Colors.white, icon: Icon(player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded), onPressed: player.playPause)),
            IconButton(iconSize: 42, color: Colors.white, icon: const Icon(Icons.skip_next_rounded), onPressed: player.next),
            IconButton(icon: Icon(repIcon, color: repColor ?? Colors.white70), onPressed: player.cycleRepeat),
          ])),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            IconButton(icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.redAccent : Colors.white70),
              onPressed: () => lib.toggleFavorite(song)),
            PopupMenuButton<double>(initialValue: player.speed, onSelected: player.setSpeed,
              itemBuilder: (c) => _speedItems,
              child: Chip(label: Text('سرعت ${player.speed}×', style: const TextStyle(color: Colors.white)), backgroundColor: Colors.white24)),
            TextButton.icon(
              onPressed: downloading ? null : () async {
                final m = ScaffoldMessenger.of(context);
                if (cached) {
                  await CacheManager.instance.deleteSong(song.id);
                  if (!mounted) return;
                  setState(() {});
                  m.showSnackBar(const SnackBar(content: Text('از حافظه پنهان حذف شد.')));
                } else {
                  setState(() => _busy = true);
                  final ok = await CacheManager.instance.download(song, catalog.baseUrl);
                  if (!mounted) return;
                  setState(() => _busy = false);
                  m.showSnackBar(SnackBar(content: Text(ok ? 'دانلود کامل شد.' : 'دانلود ناموفق بود.')));
                }
              },
              icon: Icon(cached ? Icons.offline_pin : Icons.download_for_offline_outlined, color: Colors.white),
              label: Text(downloading ? 'در حال دانلود…' : cached ? 'حذف دانلود' : 'دانلود آفلاین', style: const TextStyle(color: Colors.white))),
          ]),
        ])),
      ),
    );
  }
}