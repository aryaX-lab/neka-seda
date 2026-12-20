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
      await c.initialize().timeout(const Duration(seconds: 8));
      if (c.value.size.width <= 0 || c.value.size.height <= 0) {
        c.dispose();
        return;
      }
      c.addListener(_watch);
      await c.setLooping(true);
      await c.setVolume(1.0); // صدا روشن
      await c.play();
      if (!mounted) {
        c.dispose();
        return;
      }
      setState(() => _video = c);
    } catch (_) {
      // ویدیو نیست/خرابه → لوگو
      if (mounted) setState(() => _videoHealthy = false);
    }
  }

  void _watch() {
    final c = _video;
    if (c == null || !mounted) return;
    // فقط وقتی واقعاً فریم جلو رفت، ویدیو رو نشون بده (جلوگیری از بافت خالی/طوسی)
    final advancing = c.value.isInitialized && c.value.position > const Duration(milliseconds: 100);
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
        // پایهٔ برند (همیشه) — فلاش خاکستری نده
        DecoratedBox(decoration: BoxDecoration(gradient: AppTheme.aurora(Theme.of(context).colorScheme))),
        // ویدیو فول‌اسکرین، فقط وقتی سالمه
        if (_videoHealthy && v != null && v.value.isInitialized)
          Center(
            child: SizedBox(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.width / v.value.aspectRatio,
              child: VideoPlayer(v),
            ),
          ),
        // کپشن برند پایین (روی ویدیو)
        Align(
          alignment: Alignment.bottomCenter,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (!_videoHealthy) ...[
                  Container(
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(34),
                      boxShadow: [BoxShadow(color: AppTheme.gold.withValues(alpha: .45), blurRadius: 50, spreadRadius: 4)]),
                    child: ClipRRect(borderRadius: BorderRadius.circular(34), child: Image.asset('assets/icon.png', width: 150, height: 150)),
                  ).animate().scale(duration: 650.ms, curve: Curves.easeOutBack),
                  const SizedBox(height: 18),
                ],
                Text('نکا صدا', style: GoogleFonts.lalezar(fontSize: 34, color: AppTheme.gold))
                    .animate().fadeIn(delay: 200.ms, duration: 480.ms),
                const SizedBox(height: 4),
                Text(AppConstants.slogan2, style: TextStyle(color: AppTheme.cream.withValues(alpha: .9), fontSize: 13)),
                const SizedBox(height: 18),
                SizedBox(width: 120, child: ClipRRect(borderRadius: BorderRadius.circular(8),
                  child: const LinearProgressIndicator(minHeight: 3, backgroundColor: Colors.white24, color: AppTheme.gold))),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}