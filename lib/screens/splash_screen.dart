// lib/screens/splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  VideoPlayerController? _video;
  bool _videoHealthy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await rootBundle.load('assets/splash.mp4');
      final c = VideoPlayerController.asset('assets/splash.mp4');
      await c.initialize().timeout(const Duration(seconds: 6));
      if (c.value.size.width <= 0 || c.value.size.height <= 0) {
        c.dispose();
        return;
      }
      c.addListener(_watch);
      await c.setLooping(true);
      await c.setVolume(1.0);
      await c.play();
      if (!mounted) {
        c.dispose();
        return;
      }
      setState(() => _video = c);
    } catch (_) {}
  }

  void _watch() {
    final c = _video;
    if (c == null || !mounted) return;
    final advancing = c.value.isInitialized && c.value.position > const Duration(milliseconds: 120);
    if (advancing && !_videoHealthy) setState(() => _videoHealthy = true);
  }

  @override
  void dispose() {
    _video?.removeListener(_watch);
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = _video;
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Stack(fit: StackFit.expand, children: [
        DecoratedBox(decoration: BoxDecoration(gradient: AppTheme.aurora(Theme.of(context).colorScheme))),
        if (_videoHealthy && v != null && v.value.isInitialized)
          Opacity(
            opacity: .55,
            child: SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(width: v.value.size.width, height: v.value.size.height, child: VideoPlayer(v)),
              ),
            ),
          ),
        DecoratedBox(decoration: BoxDecoration(color: AppTheme.scrim.withValues(alpha: .55))),
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(38),
                boxShadow: [BoxShadow(color: AppTheme.gold.withValues(alpha: .45), blurRadius: 56, spreadRadius: 4)],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(38),
                child: Image.asset('assets/icon.png', width: 172, height: 172),
              ),
            ).animate().scale(duration: 700.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 22),
            Text('نکا صدا', style: GoogleFonts.lalezar(fontSize: 38, color: AppTheme.gold))
                .animate().fadeIn(delay: 220.ms, duration: 480.ms).slideY(begin: .25, end: 0),
            const SizedBox(height: 6),
            Text(AppConstants.slogan1,
                style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(AppConstants.slogan2, style: TextStyle(color: AppTheme.cream.withValues(alpha: .9), fontSize: 12.5)),
            const SizedBox(height: 28),
            SizedBox(
              width: 120,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: const LinearProgressIndicator(minHeight: 3, backgroundColor: Colors.white24, color: AppTheme.gold),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}