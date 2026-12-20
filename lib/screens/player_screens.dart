import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:marquee/marquee.dart';
import 'package:provider/provider.dart';
import '../providers/core.dart';
import '../services/core.dart';
import '../services/palette.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/cover_image.dart';
import '../widgets/ui.dart';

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
  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> with SingleTickerProviderStateMixin {
  bool _busy = false;
  bool _wave = false;
  Color? _accent;
  String? _purl;
  int _currentTab = 0;
  late final AnimationController _spinController;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _spinController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _palette(String url) async {
    _purl = url;
    final c = await dominantColor(url);
    if (mounted && _purl == url && c != null) setState(() => _accent = c);
  }

  void _sleepSheet(BuildContext context) {
  final player = context.read<PlayerProvider>();
  showModalBottomSheet(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Padding(padding: EdgeInsets.all(16), child: Text('تایمر خواب', style: TextStyle(fontWeight: FontWeight.w800))),
        ...[10, 20, 30, 45, 60].map((m) => ListTile(
              leading: const Icon(Icons.bedtime_rounded),
              title: Text('$m دقیقه'),
              subtitle: const Text('با fade out 30 ثانیه', style: TextStyle(fontSize: 11, color: Colors.white54)),
              onTap: () { player.setSleep(m); Navigator.pop(ctx); },
            )),
        if (player.sleepUntil != null)
          ListTile(
            leading: const Icon(Icons.cancel_rounded),
            title: const Text('لغو تایمر'),
            onTap: () { player.cancelSleep(); Navigator.pop(ctx); },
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
    final accent = _accent ?? AppTheme.amberVivid;
    final isFav = lib.isFavorite(song.id);
    final status = CacheManager.instance.statusOf(song.id);
    final downloading = _busy || status == 'downloading';
    final cached = status == 'cached';
    final left = player.sleepUntil?.difference(DateTime.now());

    IconData repIcon;
    Color? repColor;
    if (player.repeatMode == AppRepeatMode.one) {
      repIcon = Icons.repeat_one_on_rounded;
      repColor = accent;
    } else if (player.repeatMode == AppRepeatMode.all) {
      repIcon = Icons.repeat_on_rounded;
      repColor = accent;
    } else {
      repIcon = Icons.repeat_rounded;
      repColor = Colors.white70;
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('در حال پخش', style: GoogleFonts.lalezar(fontSize: 23, color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
                     icon: const Icon(Icons.equalizer_rounded, color: Colors.white),
                     onPressed: () => Navigator.pushNamed(context, '/equalizer'),
                     ),
          IconButton(icon: const Icon(Icons.queue_music_rounded, color: Colors.white), onPressed: () => Navigator.pushNamed(context, '/queue')),
          IconButton(icon: Icon(Icons.bedtime_rounded, color: player.sleepUntil != null ? accent : Colors.white), onPressed: () => _sleepSheet(context)),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // پس‌زمینه بلور شده
          Image.network(url, fit: BoxFit.cover, errorBuilder: (c, e, st) => Container(color: AppTheme.bg)),
          BackdropFilter(filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50), child: Container(color: Colors.black.withValues(alpha: .6))),
          
          // محتوای اصلی
          SafeArea(
            child: Column(
              children: [
                // تب‌ها
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 0, label: Text('کاور')),
                      ButtonSegment(value: 1, label: Text('متن')),
                    ],
                    selected: {_currentTab},
                    onSelectionChanged: (x) => setState(() => _currentTab = x.first),
                  ),
                ),
                
                Expanded(
                  child: IndexedStack(
                    index: _currentTab,
                    children: [
                      // تب کاور
                      _buildCoverTab(player, song, url, accent, isFav, status, downloading, cached, left, repIcon, repColor, st, catalog, lib),
                      // تب متن (Lyrics placeholder)
                      _buildLyricsTab(song),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoverTab(PlayerProvider player, song, url, accent, isFav, status, downloading, cached, left, repIcon, repColor, st, catalog, lib) {
    final coverSize = math.min(MediaQuery.of(context).size.width - 80, 320.0);
    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      children: [
        if (left != null)
          Center(
            child: Chip(
              avatar: const Icon(Icons.bedtime_rounded, size: 16, color: AppTheme.amberVivid),
              label: Text('خواب تا ${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}'),
            ),
          ),
        const SizedBox(height: 16),
        
        // کاور چرخان با پارالاکس
        Center(
          child: AnimatedBuilder(
            animation: _spinController,
            builder: (c, child) => Transform.rotate(
              angle: player.isPlaying ? _spinController.value * 2 * math.pi : 0,
              child: child,
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: accent.withValues(alpha: .5), blurRadius: 50, spreadRadius: 10)],
              ),
              child: CoverImage(url: url, size: coverSize, radius: coverSize / 2),
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        // عنوان با Marquee
        SizedBox(
          height: 32,
          child: Marquee(
            text: song.title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white),
            scrollAxis: Axis.horizontal,
            crossAxisAlignment: CrossAxisAlignment.center,
            blankSpace: 100.0,
            velocity: 30.0,
            pauseAfterRound: const Duration(seconds: 2),
            startPadding: 10.0,
            accelerationDuration: const Duration(seconds: 1),
            accelerationCurve: Curves.linear,
            decelerationDuration: const Duration(milliseconds: 500),
            decelerationCurve: Curves.easeOut,
          ),
        ),
        const SizedBox(height: 8),
        Text(song.artist, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 16)),
        const SizedBox(height: 16),
        
        // ویژوالایزر
        if (st.visualizer) Visualizer(active: player.isPlaying, color: accent, height: 50, waveform: _wave),
        Align(
          alignment: Alignment.center,
          child: TextButton.icon(
            onPressed: () => setState(() => _wave = !_wave),
            icon: Icon(_wave ? Icons.bar_chart_rounded : Icons.show_chart_rounded, color: Colors.white70),
            label: Text(_wave ? 'نوارها' : 'ویوفورم', style: const TextStyle(color: Colors.white70)),
          ),
        ),
        
        // اسلایدر زمان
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
                child: Slider(value: pos.inMilliseconds.clamp(0, maxMs).toDouble(), max: maxMs.toDouble(), onChanged: (v) => player.seek(Duration(milliseconds: v.round()))),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(Formatters.dur(pos), style: const TextStyle(color: Colors.white70)),
                  Text(Formatters.dur(dur), style: const TextStyle(color: Colors.white70)),
                ]),
              ),
            ]);
          },
        ),
        const SizedBox(height: 16),
        
        // دکمه‌های کنترل
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            IconButton(icon: Icon(Icons.shuffle_rounded, color: player.shuffle ? accent : Colors.white70), onPressed: player.toggleShuffle),
            IconButton(iconSize: 42, color: Colors.white, icon: const Icon(Icons.skip_previous_rounded), onPressed: player.previous),
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(shape: BoxShape.circle, color: accent, boxShadow: [BoxShadow(color: accent.withValues(alpha: .5), blurRadius: 24, offset: const Offset(0, 6))]),
              child: player.isBuffering
                  ? const Padding(padding: EdgeInsets.all(22), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                  : IconButton(iconSize: 46, color: AppTheme.tealDeep, icon: Icon(player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded), onPressed: player.playPause),
            ),
            IconButton(iconSize: 42, color: Colors.white, icon: const Icon(Icons.skip_next_rounded), onPressed: player.next),
            IconButton(icon: Icon(repIcon, color: repColor), onPressed: player.cycleRepeat),
          ]),
        ),
        const SizedBox(height: 16),
        
        // دکمه‌های پایین
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          IconButton(icon: Icon(isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: isFav ? AppTheme.danger : Colors.white70), onPressed: () => lib.toggleFavorite(song, autoCache: st.autoCacheFav, baseUrl: catalog.baseUrl)),
          PopupMenuButton<double>(initialValue: player.speed, onSelected: player.setSpeed, itemBuilder: (c) => _speedItems, child: Chip(label: Text('سرعت ${player.speed}×', style: const TextStyle(color: Colors.white)), backgroundColor: Colors.white24)),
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
            icon: Icon(cached ? Icons.offline_pin_rounded : Icons.download_for_offline_rounded, color: Colors.white),
            label: Text(downloading ? 'در حال دانلود…' : cached ? 'حذف دانلود' : 'دانلود آفلاین', style: const TextStyle(color: Colors.white)),
          ),
        ]),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildLyricsTab(song) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lyrics_rounded, size: 64, color: AppTheme.amberVivid.withValues(alpha: .5)),
          const SizedBox(height: 16),
          const Text('متن آهنگ به زودی اضافه می‌شود', style: TextStyle(color: Colors.white70, fontSize: 16)),
        ],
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
      appBar: AppBar(title: Text('صف پخش', style: GoogleFonts.lalezar(fontSize: 23, color: AppTheme.amberVivid))),
      body: q.isEmpty
          ? const Center(child: Text('صف خالی است.'))
          : ReorderableListView.builder(
              itemCount: q.length,
              // ignore: deprecated_member_use
              onReorder: (oldIndex, newIndex) => player.reorder(oldIndex, newIndex),
              itemBuilder: (c, i) {
                final s = q[i];
                final cur = player.currentSong?.id == s.id;
                return ListTile(
                  key: ValueKey('q${s.id}$i'),
                  leading: Icon(cur ? Icons.play_arrow_rounded : Icons.drag_handle_rounded, color: cur ? AppTheme.amberVivid : null),
                  title: Text(s.title, style: TextStyle(fontWeight: cur ? FontWeight.w800 : FontWeight.w600)),
                  subtitle: Text(s.artist),
                  trailing: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => player.removeAt(i)),
                  onTap: () => player.playAt(i),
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
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('حالت رانندگی', style: GoogleFonts.lalezar(fontSize: 26, color: AppTheme.amberVivid)),
              IconButton(iconSize: 32, color: Colors.white70, icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
            ]),
            const SizedBox(height: 12),
            Expanded(
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(player.currentSong?.title ?? 'آهنگی پخش نمی‌شود', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900), maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (player.currentSong != null) ...[const SizedBox(height: 8), Text(player.currentSong!.artist, style: const TextStyle(color: AppTheme.cream, fontSize: 16))],
                ]),
              ),
            ),
            Directionality(textDirection: TextDirection.ltr, child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _Big(icon: Icons.skip_previous_rounded, onTap: player.previous),
              _Big(icon: player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, onTap: player.playPause, primary: true),
              _Big(icon: Icons.skip_next_rounded, onTap: player.next),
            ])),
            const SizedBox(height: 22),
            SizedBox(width: double.infinity, height: 78, child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.teal, foregroundColor: Colors.white, textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              onPressed: () {
                if (jaddei.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('آهنگ جاده‌ای موجود نیست.')));
                  return;
                }
                player.playSongs(jaddei, 0, catalog.baseUrl);
              },
              icon: const Icon(Icons.route_rounded), label: const Text('پخش پلی‌لیست جاده‌ای'),
            )),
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
  final IconData icon; final VoidCallback onTap; final bool primary;
  const _Big({required this.icon, required this.onTap, this.primary = false});
  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(64), onTap: onTap,
        child: Container(
          width: primary ? 112 : 88, height: primary ? 112 : 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: primary ? const LinearGradient(colors: [AppTheme.amberVivid, AppTheme.goldLight], begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
            color: primary ? null : AppTheme.card,
            boxShadow: primary ? [BoxShadow(color: AppTheme.amberVivid.withValues(alpha: .4), blurRadius: 26, offset: const Offset(0, 8))] : null,
          ),
          child: Icon(icon, size: primary ? 56 : 42, color: primary ? AppTheme.tealDeep : Colors.white),
        ),
      );
}

class _Toggle extends StatelessWidget {
  final String label; final bool active; final VoidCallback onTap;
  const _Toggle({required this.label, required this.active, required this.onTap});
  @override
  Widget build(BuildContext context) => OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: active ? AppTheme.teal.withValues(alpha: .25) : Colors.transparent,
          foregroundColor: active ? AppTheme.amberVivid : Colors.white70,
          side: BorderSide(color: active ? AppTheme.amberVivid : Colors.white24),
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        onPressed: onTap, child: Text(label),
      );
}