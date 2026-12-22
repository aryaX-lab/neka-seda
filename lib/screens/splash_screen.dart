// lib/screens/splash_screen.dart — کامل جایگزین کن
import 'package:flutter/material.dart';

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
      backgroundColor: const Color(0xFF07100E),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/icon.png',
              width: 160,
              height: 160,
              errorBuilder: (c, e, s) => const Icon(Icons.music_note_rounded, size: 120, color: Color(0xFFFFB703)),
            ),
            const SizedBox(height: 24),
            const Text('نکا صدا', style: TextStyle(fontSize: 36, color: Color(0xFFFFB703), fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            const Text('موسیقی مازنی همیشه تو جیبته', style: TextStyle(fontSize: 14, color: Colors.white70)),
            const SizedBox(height: 32),
            const SizedBox(width: 140, child: LinearProgressIndicator(minHeight: 3, color: Color(0xFFFFB703), backgroundColor: Colors.white24)),
          ],
        ),
      ),
    );
  }
}