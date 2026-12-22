import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.of(context).pushReplacementNamed('/');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/icon.png',
              width: 180,
              height: 180,
              errorBuilder: (c, e, s) => const Icon(Icons.music_note_rounded, size: 120, color: Color(0xFFD97706)),
            ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 32),
            const Text(
              'نکا صدا',
              style: TextStyle(fontFamily: 'Estedad', fontSize: 42, fontWeight: FontWeight.w900, color: Color(0xFFD97706)),
            ).animate().fadeIn(delay: 300.ms, duration: 600.ms),
            const SizedBox(height: 12),
            const Text(
              'موسیقی مازنی همیشه تو جیبته',
              style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 15, color: Colors.white70),
            ).animate().fadeIn(delay: 500.ms, duration: 600.ms),
            const SizedBox(height: 40),
            const SizedBox(
              width: 160,
              child: LinearProgressIndicator(minHeight: 3, color: Color(0xFFD97706), backgroundColor: Colors.white24),
            ).animate().fadeIn(delay: 700.ms, duration: 600.ms),
          ],
        ),
      ),
    );
  }
}