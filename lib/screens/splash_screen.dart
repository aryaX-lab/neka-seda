import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  VideoPlayerController? _video;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await rootBundle.load('assets/splash.mp4');
      final c = VideoPlayerController.asset('assets/splash.mp4');
      await c.initialize().timeout(const Duration(seconds: 8));
      await c.setLooping(true);
      await c.setVolume(1.0); // با صدا
      await c.play();
      if (!mounted) {
        c.dispose();
        return;
      }
      setState(() {
        _video = c;
        _ready = true;
      });
    } catch (_) {
      if (mounted) setState(() => _ready = false);
    }
  }

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = _video;
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Stack(fit: StackFit.expand, children: [
        if (_ready && v != null && v.value.isInitialized)
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: v.value.size.width,
                height: v.value.size.height,
                child: VideoPlayer(v),
              ),
            ),
          )
        else
          Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(36),
                  boxShadow: [BoxShadow(color: AppTheme.gold.withValues(alpha: .35), blurRadius: 48, spreadRadius: 6)],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(36),
                  child: Image.asset('assets/icon.png', width: 168, height: 168),
                ),
              ).animate().scale(duration: 650.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 22),
              Text('نکا صدا',
                  style: GoogleFonts.lalezar(fontSize: 34, color: AppTheme.gold)),
              const SizedBox(height: 6),
              Text('با نکا صدا، موسیقی مازنی همیشه تو جیبته',
                  style: TextStyle(color: AppTheme.cream.withValues(alpha: .85), fontSize: 13)),
              const SizedBox(height: 30),
              const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppTheme.gold)),
            ]),
          ),
      ]),
    );
  }
}