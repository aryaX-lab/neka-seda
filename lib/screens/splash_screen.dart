import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat(reverse: true);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) Navigator.of(context).pushReplacementNamed('/');
    });
  }

  @override
  void dispose() {
    _spinController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(decoration: BoxDecoration(gradient: AppTheme.aurora(Theme.of(context).colorScheme))),
          ...List.generate(20, (i) {
            final random = math.Random(i);
            return Positioned(
              left: random.nextDouble() * MediaQuery.of(context).size.width,
              top: random.nextDouble() * MediaQuery.of(context).size.height,
              child: Container(
                width: random.nextDouble() * 4 + 2,
                height: random.nextDouble() * 4 + 2,
                decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.amberVivid.withValues(alpha: random.nextDouble() * 0.5 + 0.2)),
              ).animate(onPlay: (controller) => controller.repeat()).moveY(
                begin: 0, end: -100, duration: Duration(milliseconds: 3000 + random.nextInt(2000)), curve: Curves.easeInOut,
              ).fadeIn(duration: 500.ms).fadeOut(duration: 500.ms),
            );
          }),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _spinController,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _spinController.value * 2 * math.pi,
                      child: Container(
                        decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: AppTheme.amberVivid.withValues(alpha: 0.6), blurRadius: 60, spreadRadius: 10)]),
                        child: ClipOval(child: Image.asset('assets/icon.png', width: 180, height: 180)),
                      ),
                    );
                  },
                ).animate().scale(duration: 800.ms, curve: Curves.easeOutBack),
                const SizedBox(height: 32),
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Opacity(opacity: 0.7 + (_pulseController.value * 0.3), child: child);
                  },
                  child: Text('نکا صدا', style: const TextStyle(fontFamily: 'Lalezar', fontSize: 42, color: AppTheme.amberVivid, shadows: [Shadow(color: AppTheme.amberVivid, blurRadius: 20)])),
                ).animate().fadeIn(delay: 300.ms, duration: 600.ms),
                const SizedBox(height: 12),
                Text(AppConstants.slogan1, style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 16, color: Colors.white, fontWeight: FontWeight.w700)).animate().fadeIn(delay: 500.ms, duration: 600.ms),
                const SizedBox(height: 8),
                Text(AppConstants.slogan2, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 13, color: AppTheme.cream.withValues(alpha: 0.8))).animate().fadeIn(delay: 700.ms, duration: 600.ms),
                const SizedBox(height: 40),
                SizedBox(width: 140, child: ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(minHeight: 4, backgroundColor: Colors.white.withValues(alpha: 0.2), valueColor: AlwaysStoppedAnimation<Color>(AppTheme.amberVivid)))).animate().fadeIn(delay: 900.ms, duration: 600.ms),
              ],
            ),
          ),
          Positioned(bottom: 40, left: 0, right: 0, child: Center(child: Text('نسخه ${AppConstants.appVersion}', style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 12, color: Colors.white54)))),
        ],
      ),
    );
  }
}