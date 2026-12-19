import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/core.dart';
import '../services/core.dart';
import '../utils/formatters.dart';
import '../widgets/cover_image.dart';
import '../widgets/ui.dart';

const List<PopupMenuItem<double>> _speedItems = [
  PopupMenuItem(value: 0.5, child: Text('0.5\u00d7')),
  PopupMenuItem(value: 0.75, child: Text('0.75\u00d7')),
  PopupMenuItem(value: 1.0, child: Text('1\u00d7')),
  PopupMenuItem(value: 1.25, child: Text('1.25\u00d7')),
  PopupMenuItem(value: 1.5, child: Text('1.5\u00d7')),
  PopupMenuItem(value: 2.0, child: Text('2\u00d7')),
];

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});
  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> with SingleTickerProviderStateMixin {
  bool _busy = false;
  Color? _accent;
  String? _purl;
  bool _wave = false;
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  Future<void> _palette(String url) async {
    _purl = url;
    try {
      final p = await PaletteGenerator.fromImageProvider(NetworkImage(url), maximumColorCount: 8);
      if (mounted && _purl == url) {
        setState(() => _accent = p.dominantColor?.color ?? p.vibrantColor?.color);
      }
    } catch (_) {}
  }

  void _sleepSheet(BuildContext context) {
    final player = context.read<PlayerProvider>();
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('تایمر خواب', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          ...[10, 20, 30, 45, 60].map(
            (m) => ListTile(
              leading: const Icon(Icons.bedtime),
              title: Text('$m دقیقه'),
              onTap: () {
                player.setSleep(m);
                Navigator.pop(ctx);
              },
            ),
          ),
          if (player.sleepUntil != null)
            ListTile(
              leading: const Icon(Icons.cancel),
              title: const Text('لغو تایمر'),
              onTap: () {
                player.cancelSleep();
                Navigator.pop(ctx);
              },
            ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final lib = context.watch<LibraryProvider>();
    final catalog = context.read<CatalogProvider>();
    final st = context.watch<SettingsProvider>();
    final song = player.currentSong;

    if (song == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('در حال پخش')),
        body: const Center(child: Text('آهنگی انتخاب نشده است.')),
      );
    }

    final url = song.absoluteCoverUrl(catalog.baseUrl);
    if (_purl != url) _palette(url);
    final accent = _accent ?? Theme.of(context).colorScheme.primary;
    final isFav = lib.isFavorite(song.id);
    final status = CacheManager.instance.statusOf(song.id);
    final downloading = _busy || status == 'downloading';
    final cached = status == 'cached';
    final coverSize = math.min(MediaQuery.of(context).size.width - 90, 340.0);

    IconData repIcon;
    Color? repColor;
    if (player.repeatMode == AppRepeatMode.one) {
      repIcon = Icons.repeat_one_on;
      repColor = accent;
    } else if (player.repeatMode == AppRepeatMode.all) {
      repIcon = Icons.repeat_on;
      repColor = accent;
    } else {
      repIcon = Icons.repeat;
      repColor = null;
    }

    final left = player.sleepUntil?.difference(DateTime.now());

    return PopScope(
      canPop: true,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text('در حال پخش'),
          actions: [
            IconButton(
              icon: const Icon(Icons.queue_music),
              onPressed: () => Navigator.pushNamed(context, '/queue'),
            ),
            IconButton(
              icon: Icon(Icons.bedtime, color: player.sleepUntil != null ? accent : null),
              onPressed: () => _sleepSheet(context),
            ),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () => Share.share(
                '${song.title} \u2014 ${song.artist}\n${song.absoluteAudioUrl(catalog.baseUrl)}',
              ),
            ),
          ],
        ),
        body: BlurCover(
          url: url,
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 8),
              children: [
                if (left != null)
                  Center(
                    child: Chip(
                      avatar: const Icon(Icons.bedtime, size: 16),
                      label: Text(
                        'خواب تا ${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}',
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Center(
                  child: AnimatedBuilder(
                    animation: _spin,
                    builder: (c, child) => Transform.rotate(
                      angle: player.isPlaying ? _spin.value * 2 * math.pi : 0,
                      child: child,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: accent.withValues(alpha: .5), blurRadius: 40),
                        ],
                      ),
                      child: CoverImage(url: url, size: coverSize, radius: coverSize / 2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  song.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  song.artist,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                if (st.visualizer) Visualizer(active: player.isPlaying, color: accent, height: 44, waveform: _wave),
                Align(
                  alignment: Alignment.center,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _wave = !_wave),
                    icon: Icon(_wave ? Icons.bar_chart : Icons.show_chart, color: Colors.white70),
                    label: Text(
                      _wave ? 'نوارها' : 'ویوفورم',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
                StreamBuilder<Duration>(
                  stream: player.handler.player.positionStream,
                  initialData: player.position,
                  builder: (c, snap) {
                    final pos = snap.data ?? Duration.zero;
                    final dur = player.duration;
                    final maxMs = dur.inMilliseconds <= 0 ? 1 : dur.inMilliseconds;
                    return Column(children: [
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(activeTrackColor: accent, thumbColor: Colors.white),
                        child: Slider(
                          value: pos.inMilliseconds.clamp(0, maxMs).toDouble(),
                          max: maxMs.toDouble(),
                          onChanged: (v) => player.seek(Duration(milliseconds: v.round())),
                        ),
                      ),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text(Formatters.dur(pos), style: const TextStyle(color: Colors.white70)),
                        Text(Formatters.dur(dur), style: const TextStyle(color: Colors.white70)),
                      ]),
                    ]);
                  },
                ),
                const SizedBox(height: 8),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                    IconButton(
                      icon: Icon(Icons.shuffle, color: player.shuffle ? accent : Colors.white70),
                      onPressed: player.toggleShuffle,
                    ),
                    IconButton(
                      iconSize: 42,
                      color: Colors.white,
                      icon: const Icon(Icons.skip_previous_rounded),
                      onPressed: player.previous,
                    ),
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent,
                        boxShadow: [
                          BoxShadow(
                            color: accent.withValues(alpha: .5),
                            blurRadius: 24,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: player.isBuffering
                          ? const Padding(
                              padding: EdgeInsets.all(22),
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                            )
                          : IconButton(
                              iconSize: 46,
                              color: Colors.white,
                              icon: Icon(player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                              onPressed: player.playPause,
                            ),
                    ),
                    IconButton(
                      iconSize: 42,
                      color: Colors.white,
                      icon: const Icon(Icons.skip_next_rounded),
                      onPressed: player.next,
                    ),
                    IconButton(icon: Icon(repIcon, color: repColor ?? Colors.white70), onPressed: player.cycleRepeat),
                  ]),
                ),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  IconButton(
                    icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.redAccent : Colors.white70),
                    onPressed: () => lib.toggleFavorite(song, autoCache: st.autoCacheFav, baseUrl: catalog.baseUrl),
                  ),
                  PopupMenuButton<double>(
                    initialValue: player.speed,
                    onSelected: player.setSpeed,
                    itemBuilder: (c) => _speedItems,
                    child: Chip(
                      label: Text('سرعت ${player.speed}\u00d7', style: const TextStyle(color: Colors.white)),
                      backgroundColor: Colors.white24,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: downloading
                        ? null
                        : () async {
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
                              m.showSnackBar(SnackBar(
                                  content: Text(ok ? 'دانلود کامل شد.' : 'دانلود ناموفق بود.')));
                            }
                          },
                    icon: Icon(cached ? Icons.offline_pin : Icons.download_for_offline_outlined, color: Colors.white),
                    label: Text(
                      downloading ? 'در حال دانلود\u2026' : cached ? 'حذف دانلود' : 'دانلود آفلاین',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final q = player.queue;
    return Scaffold(
      appBar: AppBar(title: const Text('صف پخش')),
      body: q.isEmpty
          ? const Center(child: Text('صف خالی است.'))
          : ReorderableListView.builder(
              itemCount: q.length,
              // ignore: deprecated_member_use

              onReorder: (oldIndex, newIndex) => player.reorder(oldIndex, newIndex),
              itemBuilder: (c, i) {
                final s = q[i];
                final cur = player.currentSong?.id == s.id;
                return Dismissible(
                  key: ValueKey('${s.id}$i'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 24),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => player.removeAt(i),
                  child: ListTile(
                    key: ValueKey('t${s.id}$i'),
                    leading: Icon(cur ? Icons.play_arrow : Icons.drag_handle),
                    title: Text(s.title, style: TextStyle(fontWeight: cur ? FontWeight.w800 : null)),
                    subtitle: Text(s.artist),
                    onTap: () => player.playAt(i),
                  ),
                );
              },
            ),
    );
  }
}

class DrivingModeScreen extends StatelessWidget {
  const DrivingModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final catalog = context.read<CatalogProvider>();
    final jaddei = catalog.byGenre('jaddei');

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text(
                'حالت رانندگی',
                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
              ),
              IconButton(
                iconSize: 32,
                color: Colors.white,
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ]),
            const SizedBox(height: 20),
            Expanded(
              child: Center(
                child: Text(
                  player.currentSong?.title ?? 'آهنگی پخش نمی‌شود',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _Big(icon: Icons.skip_previous_rounded, onTap: player.previous),
                _Big(
                  icon: player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  onTap: player.playPause,
                  primary: true,
                ),
                _Big(icon: Icons.skip_next_rounded, onTap: player.next),
              ]),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 80,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.orange.shade700,
                  textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  if (jaddei.isEmpty) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('آهنگ جاده‌ای موجود نیست.')));
                    return;
                  }
                  player.playSongs(jaddei, 0, catalog.baseUrl);
                },
                icon: const Icon(Icons.route),
                label: const Text('پخش پلی‌لیست جاده‌ای'),
              ),
            ),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _Toggle(label: 'تصادفی', active: player.shuffle, onTap: player.toggleShuffle),
              _Toggle(label: 'تکرار', active: player.repeatMode != AppRepeatMode.off, onTap: player.cycleRepeat),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _Big extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
  const _Big({required this.icon, required this.onTap, this.primary = false});

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(60),
        onTap: onTap,
        child: Container(
          width: primary ? 110 : 90,
          height: primary ? 110 : 90,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: primary ? Colors.orange.shade700 : Colors.white12,
          ),
          child: Icon(icon, size: primary ? 56 : 44, color: Colors.white),
        ),
      );
}

class _Toggle extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _Toggle({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) => OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: active ? Colors.orange : Colors.white70,
          side: BorderSide(color: active ? Colors.orange : Colors.white38),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: const TextStyle(fontSize: 18),
        ),
        onPressed: onTap,
        child: Text(label),
      );
}