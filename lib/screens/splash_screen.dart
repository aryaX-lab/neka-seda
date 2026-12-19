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
  @override State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  VideoPlayerController? _video;
  bool _showVideo = false;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      await rootBundle.load('assets/splash.mp4');
      final c = VideoPlayerController.asset('assets/splash.mp4');
      await c.initialize().timeout(const Duration(seconds: 8));
      // فقط اگر ویدیو ترک تصویر واقعی دارد نشان بده (جلوگیری از صفحه طوسی)
      final hasFrame = c.value.isInitialized && c.value.size.width > 0 && c.value.size.height > 0;
      await c.setLooping(true);
      await c.setVolume(1.0);
      await c.play();
      if (!mounted) { c.dispose(); return; }
      setState(() { _video = c; _showVideo = hasFrame; });
    } catch (_) {
      if (mounted) setState(() => _showVideo = false);
    }
  }

  @override void dispose() { _video?.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final v = _video;
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Stack(fit: StackFit.expand, children: [
        // پس‌زمینه برند همیشه
        DecoratedBox(decoration: BoxDecoration(gradient: AppTheme.hero(Theme.of(context).colorScheme))),
        if (_showVideo && v != null && v.value.isInitialized)
          Center(child: AspectRatio(aspectRatio: v.value.aspectRatio, child: VideoPlayer(v)))
        else
          Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(36),
                  boxShadow: [BoxShadow(color: AppTheme.gold.withValues(alpha: .4), blurRadius: 48, spreadRadius: 6)]),
                child: ClipRRect(borderRadius: BorderRadius.circular(36), child: Image.asset('assets/icon.png', width: 168, height: 168)),
              ).animate().scale(duration: 650.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 22),
              Text('نکا صدا', style: GoogleFonts.lalezar(fontSize: 36, color: AppTheme.gold)),
              const SizedBox(height: 6),
              Text(AppConstants.slogan1, style: TextStyle(color: Colors.white.withValues(alpha: .95), fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(AppConstants.slogan2, style: TextStyle(color: AppTheme.cream.withValues(alpha: .85), fontSize: 12)),
              const SizedBox(height: 30),
              const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppTheme.gold)),
            ]),
          ),
      ]),
    );
  }
}