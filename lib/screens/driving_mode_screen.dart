import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/player_provider.dart';
import '../services/audio_handler.dart';

class DrivingModeScreen extends StatelessWidget {
  const DrivingModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final catalog = context.read<CatalogProvider>();
    final jaddei = catalog.byGenre('jaddei');

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('حالت رانندگی',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold)),
                  IconButton(
                      iconSize: 32,
                      color: Colors.white,
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context)),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Center(
                  child: Text(
                    player.currentSong?.title ?? 'آهنگی پخش نمی‌شود',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _BigButton(
                        icon: Icons.skip_previous_rounded,
                        onTap: player.previous),
                    _BigButton(
                        icon: player.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        onTap: player.playPause,
                        primary: true),
                    _BigButton(
                        icon: Icons.skip_next_rounded, onTap: player.next),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 80,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.orange.shade700,
                      textStyle: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  onPressed: () async {
                    if (jaddei.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('آهنگ جاده‌ای موجود نیست.')));
                      return;
                    }
                    await player.playSongs(jaddei, 0, catalog.baseUrl);
                  },
                  icon: const Icon(Icons.route),
                  label: const Text('پخش پلی‌لیست جاده‌ای'),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _SmallToggle(
                      label: 'تصادفی',
                      active: player.shuffle,
                      onTap: player.toggleShuffle),
                  _SmallToggle(
                      label: 'تکرار',
                      active: player.repeatMode != AppRepeatMode.off,
                      onTap: player.cycleRepeat),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
  const _BigButton(
      {required this.icon, required this.onTap, this.primary = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(60),
      onTap: onTap,
      child: Container(
        width: primary ? 110 : 90,
        height: primary ? 110 : 90,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: primary ? Colors.orange.shade700 : Colors.white12,
        ),
        child: Icon(icon, size: primary ? 56 : 44, color: Colors.white),
      ),
    );
  }
}

class _SmallToggle extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _SmallToggle(
      {required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: active ? Colors.orange : Colors.white70,
        side: BorderSide(color: active ? Colors.orange : Colors.white38),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: const TextStyle(fontSize: 18),
      ),
      onPressed: onTap,
      child: Text(label),
    );
  }
}