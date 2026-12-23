import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/liquid_glass.dart';

class DrivingScreen extends StatelessWidget {
  const DrivingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlayerProvider>();
    final cat = context.read<CatalogProvider>();
    final jaddei = cat.byGenre('jaddei');

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('حالت رانندگی', style: TextStyle(fontFamily: 'Estedad', fontSize: 26, color: AppTheme.amberVivid)),
                  IconButton(
                    iconSize: 32,
                    color: Colors.white70,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        p.currentSong?.title ?? 'آهنگی پخش نمی‌شود',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (p.currentSong != null) ...[
                        const SizedBox(height: 8),
                        Text(p.currentSong!.artist, style: const TextStyle(color: AppTheme.cream, fontSize: 16)),
                      ],
                    ],
                  ),
                ),
              ),
              Glass(
                radius: 32,
                blur: 18,
                padding: const EdgeInsets.all(18),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _big(Icons.skip_previous_rounded, p.previous, false),
                      _big(p.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, p.playPause, true),
                      _big(Icons.skip_next_rounded, p.next, false),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 78,
                child: FilledButton.icon(
                  onPressed: () {
                    if (jaddei.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('آهنگ جاده‌ای نیست.')));
                      return;
                    }
                    p.playSongs(jaddei, 0, cat.baseUrl);
                  },
                  icon: const Icon(Icons.route_rounded),
                  label: const Text('پخش پلی‌لیست جاده‌ای'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _big(IconData i, VoidCallback f, bool primary) {
    return InkWell(
      borderRadius: BorderRadius.circular(64),
      onTap: f,
      child: Container(
        width: primary ? 112 : 88,
        height: primary ? 112 : 88,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: primary ? const LinearGradient(colors: [AppTheme.amberVivid, AppTheme.goldLight]) : null,
          color: primary ? null : AppTheme.card,
        ),
        child: Icon(i, size: primary ? 56 : 42, color: primary ? AppTheme.tealDeep : Colors.white),
      ),
    );
  }
}