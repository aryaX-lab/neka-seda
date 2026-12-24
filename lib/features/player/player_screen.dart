import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/library_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/cache_manager.dart';
import '../../services/ai_assistant.dart';
import '../../services/rating_service.dart';
import '../../services/gesture_service.dart';
import '../../services/palette.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/liquid_glass.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../core/icons/app_icons.dart';
import '../../widgets/vinyl_cover.dart';
import '../../widgets/cover_image.dart';
import '../../widgets/visualizer.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  int _tab = 0, _mode = 0;
  Color? _accent;
  String? _purl;
  bool _busy = false;

  Future<void> _pal(String u) async {
    _purl = u;
    final c = await dominantColor(u);
    if (mounted && _purl == u && c != null) { setState(() => _accent = c); }
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final lib = context.watch<LibraryProvider>();
    final cat = context.read<CatalogProvider>();
    final st = context.watch<SettingsProvider>();
    context.watch<CacheManager>();
    final song = player.currentSong;
    if (song == null) {
      return Scaffold(appBar: AppBar(title: const Text('پخش')), body: const Center(child: Text('آهنگی انتخاب نشده.')));
    }
    final url = song.absoluteCoverUrl(cat.baseUrl);
    if (_purl != url) { _pal(url); }
    final accent = _accent ?? AppTheme.amberVivid;
    final fav = lib.isFavorite(song.id);
    final cached = CacheManager.instance.statusOf(song.id) == 'cached';
    final downloading = _busy || CacheManager.instance.statusOf(song.id) == 'downloading';
    final left = player.sleepLeft;
    final coverSize = math.min(MediaQuery.of(context).size.width - 60, 340).toDouble();
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(player.isPlaying ? 'در حال پخش' : 'پخش متوقف', style: const TextStyle(fontFamily: 'Lalezar', fontSize: 22, color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(icon: const AppIcon('eq', color: Colors.white), onPressed: () => Navigator.pushNamed(context, '/equalizer')),
          IconButton(icon: const AppIcon('queue', color: Colors.white), onPressed: () => Navigator.pushNamed(context, '/queue')),
          IconButton(icon: AppIcon('sleep', color: left != null ? accent : Colors.white), onPressed: () => _sleep(context)),
          IconButton(icon: const AppIcon('music', color: Colors.white), onPressed: () => Navigator.pushNamed(context, '/mazandaran')),
          IconButton(icon: const AppIcon('search', color: Colors.white), onPressed: () => _voiceCommand(context)),
        ],
      ),
      body: SwipeGestureDetector(
        onSwipeLeft: () => player.next(),
        onSwipeRight: () => player.previous(),
        onSwipeUp: () { /* volume up - future */ },
        onSwipeDown: () { /* volume down - future */ },
        child: Stack(fit: StackFit.expand, children: [
        Image.network(url, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: AppTheme.bg)),
        BackdropFilter(filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24), child: Container(color: Colors.black.withValues(alpha: .6))),
        SafeArea(child: Column(children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: SegmentedButton<int>(segments: const [ButtonSegment(value: 0, label: Text('کاور')), ButtonSegment(value: 1, label: Text('متن'))], selected: {_tab}, onSelectionChanged: (x) { Haptics.selection(); setState(() => _tab = x.first); })),
          Expanded(child: _tab == 0 ? ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
            if (left != null) Center(child: Chip(avatar: const AppIcon('sleep', size: 14, color: AppTheme.amberVivid), label: Text('خواب تا ${FaNum.duration(left)}'))),
            const SizedBox(height: 12),
            Center(child: Stack(alignment: Alignment.center, children: [
              SizedBox(width: coverSize, height: coverSize, child: ParticleVisualizer(isActive: player.isPlaying, color: accent)),
              VinylCover(url: url, size: coverSize, isPlaying: player.isPlaying),
            ])),
            const SizedBox(height: 22),
            Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Lalezar', fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
            const SizedBox(height: 4),
            Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Colors.white70)),
            const SizedBox(height: 14),
            if (st.visualizer) Glass(radius: 22, blur: 14, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), child: ValueListenableBuilder<int>(valueListenable: player.sessionIdNotifier, builder: (c, sid, _) => SpectrumVisualizer(active: player.isPlaying, color: accent, height: 54, mode: _mode, sessionId: sid))),
            Align(alignment: Alignment.center, child: TextButton.icon(onPressed: () { Haptics.selection(); setState(() => _mode = (_mode + 1) % 3); }, icon: const AppIcon('stats', size: 16, color: Colors.white70), label: Text(['نوار', 'موج', 'آینه'][_mode], style: const TextStyle(color: Colors.white70, fontSize: 12)))),
            StreamBuilder<Duration>(stream: player.handler.player.positionStream, initialData: player.position, builder: (c, snap) {
              final pos = snap.data ?? Duration.zero;
              final dur = player.duration;
              final max = dur.inMilliseconds <= 0 ? 1 : dur.inMilliseconds;
              return Directionality(textDirection: TextDirection.ltr, child: Column(children: [
                SliderTheme(data: SliderTheme.of(context).copyWith(activeTrackColor: accent, thumbColor: Colors.white), child: Slider(value: pos.inMilliseconds.clamp(0, max).toDouble(), max: max.toDouble(), onChanged: (v) => player.seek(Duration(milliseconds: v.round())))),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(FaNum.duration(pos), style: const TextStyle(color: Colors.white70, fontSize: 12)), Text(FaNum.duration(dur), style: const TextStyle(color: Colors.white70, fontSize: 12))]),
              ]));
            }),
            const SizedBox(height: 14),
            Directionality(textDirection: TextDirection.ltr, child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              IconButton(icon: AppIcon('shuffle', color: player.shuffle ? accent : Colors.white70), onPressed: () { Haptics.selection(); player.toggleShuffle(); }),
              IconButton(iconSize: 40, color: Colors.white, icon: const AppIcon('prev', size: 34, color: Colors.white), onPressed: () { Haptics.medium(); player.previous(); }),
              Glass(radius: 44, blur: 16, padding: const EdgeInsets.all(4), child: SizedBox(width: 76, height: 76, child: player.isBuffering ? const Padding(padding: EdgeInsets.all(22), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)) : IconButton(iconSize: 44, icon: AppIcon(player.isPlaying ? 'pause' : 'play', size: 44, color: accent), onPressed: () { Haptics.medium(); player.playPause(); }))),
              IconButton(iconSize: 40, color: Colors.white, icon: const AppIcon('next', size: 34, color: Colors.white), onPressed: () { Haptics.medium(); player.next(); }),
              IconButton(icon: AppIcon(player.repeatMode == AppRepeatMode.one ? 'repeatOne' : 'repeat', color: player.repeatMode == AppRepeatMode.off ? Colors.white70 : accent), onPressed: () { Haptics.selection(); player.cycleRepeat(); }),
            ])),
                        const SizedBox(height: 20),
            const Text('آهنگ‌های مشابه', style: TextStyle(fontFamily: 'Lalezar', fontSize: 18, color: AppTheme.amberVivid)),
            const SizedBox(height: 8),
            SizedBox(height: 100, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: NekaAI.suggestSimilar(song, cat.allSongs).take(5).length, separatorBuilder: (c, i) => const SizedBox(width: 12), itemBuilder: (c, i) {
              final similar = NekaAI.suggestSimilar(song, cat.allSongs)[i];
              return InkWell(onTap: () { player.playSongs([similar], 0, cat.baseUrl); }, child: SizedBox(width: 80, child: Column(children: [CoverImage(url: similar.absoluteCoverUrl(cat.baseUrl), size: 72, radius: 12), const SizedBox(height: 4), Text(similar.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10))])));
            })),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              IconButton(icon: AppIcon('heart', color: fav ? AppTheme.danger : Colors.white70), onPressed: () { Haptics.favorite(); lib.toggleFavorite(song, autoCache: st.autoCacheFav, baseUrl: cat.baseUrl); }),
              PopupMenuButton<double>(initialValue: player.speed, onSelected: player.setSpeed, itemBuilder: (c) => const [PopupMenuItem(value: 0.5, child: Text('۰.۵×')), PopupMenuItem(value: 1.0, child: Text('۱×')), PopupMenuItem(value: 1.5, child: Text('۱.۵×')), PopupMenuItem(value: 2.0, child: Text('۲×'))], child: Chip(label: Text('سرعت ${FaNum.fa(player.speed.toString())}×', style: const TextStyle(color: Colors.white)), backgroundColor: Colors.white24)),
                            IconButton(icon: const AppIcon('stats', color: Colors.white70), onPressed: () => _rate(context, song)),
              TextButton.icon(onPressed: downloading ? null : () async { if (cached) { await CacheManager.instance.deleteSong(song.id); if (mounted) { setState(() {}); } } else { setState(() => _busy = true); await CacheManager.instance.download(song, cat.baseUrl); if (mounted) { setState(() => _busy = false); } } }, icon: AppIcon(cached ? 'check' : 'download', color: Colors.white, size: 20), label: Text(downloading ? 'در حال دانلود…' : cached ? 'حذف دانلود' : 'دانلود آفلاین', style: const TextStyle(color: Colors.white))),
            ]),
          ]) : const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [AppIcon('lyrics', size: 64, color: Colors.white38), SizedBox(height: 16), Text('متن آهنگ به زودی', style: TextStyle(color: Colors.white70))]))),
        ])),
      ]),
        ),
    );
  }

      void _rate(BuildContext c, dynamic song) {
    final current = RatingService.getRating(song.id);
    final currentStars = current?['stars'] as int? ?? 0;
    showDialog(
      context: c,
      builder: (x) => AlertDialog(
        title: const Text('امتیاز به این آهنگ'),
        content: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (i) => IconButton(
            icon: Icon(i < currentStars ? Icons.star : Icons.star_border, color: AppTheme.amberVivid, size: 32),
            onPressed: () { RatingService.rate(song.id, i + 1); Navigator.pop(x); ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('امتیاز ثبت شد!'))); },
          )),
        ),
      ),
    );
  }void _voiceCommand(BuildContext c) {
    Haptics.selection();
    ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('کنترل صوتی: بگو "پخش"، "توقف"، "بعدی"')));
  }
  void _sleep(BuildContext c) {
    final p = c.read<PlayerProvider>();
    showModalBottomSheet(context: c, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))), builder: (x) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(height: 10),
      Container(width: 42, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
      const Padding(padding: EdgeInsets.all(16), child: Text('تایمر خواب', style: TextStyle(fontWeight: FontWeight.w800))),
      if (p.sleepLeft != null) ListTile(leading: const AppIcon('sleep', color: AppTheme.amberVivid), title: Text('زمان باقی‌مانده: ${FaNum.duration(p.sleepLeft!)}'), trailing: TextButton(onPressed: () { p.cancelSleep(); Navigator.pop(x); }, child: const Text('لغو'))),
      ...[10, 20, 30, 45, 60].map((m) => ListTile(leading: const AppIcon('sleep', color: AppTheme.amberVivid), title: Text('${FaNum.count(m)} دقیقه'), onTap: () { Haptics.selection(); p.setSleep(m); Navigator.pop(x); })),
      const SizedBox(height: 8),
    ])));
  }
}