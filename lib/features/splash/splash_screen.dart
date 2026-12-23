import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/player_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final handler = context.read<PlayerProvider>().handler;
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (e) { /* session optional */ }
    try {
      await AudioService.init(
        builder: () => handler,
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'com.example.neka_seda.audio',
          androidNotificationChannelName: 'Neka Seda',
          androidNotificationOngoing: true,
          androidStopForegroundOnPause: true,
        ),
      );
    } catch (e) { /* background optional */ }
    await Future.delayed(const Duration(milliseconds: 1800));
    if (mounted) Navigator.of(context).pushReplacementNamed('/shell');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.bg,
    body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Image.asset('assets/icon.png', width: 180, height: 180, errorBuilder: (c, e, s) => const Icon(Icons.music_note_rounded, size: 120, color: AppTheme.amberVivid))
          .animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
      const SizedBox(height: 32),
      const Text('نکا صدا', style: TextStyle(fontFamily: 'Estedad', fontSize: 42, fontWeight: FontWeight.w900, color: AppTheme.amberVivid)).animate().fadeIn(delay: 300.ms, duration: 600.ms),
      const SizedBox(height: 12),
      const Text('موسیقی مازنی همیشه تو جیبته', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 15, color: Colors.white70)).animate().fadeIn(delay: 500.ms, duration: 600.ms),
      const SizedBox(height: 40),
      const SizedBox(width: 160, child: LinearProgressIndicator(minHeight: 3, color: AppTheme.amberVivid, backgroundColor: Colors.white24)).animate().fadeIn(delay: 700.ms, duration: 600.ms),
    ])),
  );
}