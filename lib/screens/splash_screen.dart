import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:video_player/video_player.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  VideoPlayerController? _video;

  @override
  void initState() {
    super.initState();
    _tryLoadVideo();
  }

  Future<void> _tryLoadVideo() async {
    try {
      await rootBundle.load('assets/splash.mp4');
      final c = VideoPlayerController.asset('assets/splash.mp4');
      await c.initialize();
      if (!mounted) return;
      setState(() => _video = c);
      c.play();
    } catch (_) {
      // فایل ویدیو وجود ندارد → لوگوی ثابت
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
      backgroundColor: const Color(0xFF0B0F0E),
      body: Center(
        child: v != null && v.value.isInitialized
            ? AspectRatio(
                aspectRatio: v.value.aspectRatio,
                child: VideoPlayer(v),
              )
            : Column(mainAxisSize: MainAxisSize.min, children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(32),
                  child: Image.asset('assets/icon.png', width: 150, height: 150),
                ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                const SizedBox(height: 18),
                const Text('نکا صدا',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Color(0xFFE8B34B)),
                ),
              ]),
      ),
    );
  }
}