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
  final List<_Particle> _particles = List.generate(24, (i) => _Particle.random(i));

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat(reverse: true);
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
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // پس‌زمینه گرادیان aurora
          DecoratedBox(decoration: BoxDecoration(gradient: AppTheme.aurora(Theme.of(context).colorScheme))),

          // ذرات شناور
          ..._particles.map((p) => Positioned(
                left: p.x * size.width,
                top: p.y * size.height,
                child: Container(
                  width: p.size,
                  height: p.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.amberVivid.withValues(alpha: p.alpha),
                    boxShadow: [BoxShadow(color: AppTheme.amberVivid.withValues(alpha: p.alpha * 0.6), blurRadius: 8)],
                  ),
                ).animate(onPlay: (c) => c.repeat()).moveY(
                  begin: 0, end: -120, duration: Duration(milliseconds: p.duration), curve: Curves.easeInOut,
                ).fadeIn(duration: 400.ms).fadeOut(duration: 400.ms),
              )),

          // محتوای اصلی
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // لوگو با چرخش + درخشش
                AnimatedBuilder(
                  animation: _spinController,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _spinController.value * 2 * math.pi,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: AppTheme.amberVivid.withValues(alpha: 0.7), blurRadius: 80, spreadRadius: 12),
                            BoxShadow(color: AppTheme.teal.withValues(alpha: 0.4), blurRadius: 60, spreadRadius: 6),
                          ],
                        ),
                        child: ClipOval(child: Image.asset('assets/icon.png', width: 200, height: 200)),
                      ),
                    );
                  },
                ).animate().scale(duration: 900.ms, curve: Curves.easeOutBack),

                const SizedBox(height: 40),

                // عنوان با pulse
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: 0.75 + (_pulseController.value * 0.25),
                      child: Transform.scale(scale: 0.98 + _pulseController.value * 0.04, child: child),
                    );
                  },
                  child: Text(
                    'نکا صدا',
                    style: TextStyle(
                      fontFamily: 'Lalezar',
                      fontSize: 48,
                      color: AppTheme.amberVivid,
                      shadows: [
                        Shadow(color: AppTheme.amberVivid.withValues(alpha: 0.6), blurRadius: 24),
                      ],
                    ),
                  ),
                ).animate().fadeIn(delay: 300.ms, duration: 700.ms),

                const SizedBox(height: 14),

                Text(
                  AppConstants.slogan1,
                  style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 17, color: Colors.white, fontWeight: FontWeight.w700),
                ).animate().fadeIn(delay: 500.ms, duration: 700.ms),

                const SizedBox(height: 8),

                Text(
                  AppConstants.slogan2,
                  style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 13, color: AppTheme.cream.withValues(alpha: 0.85)),
                ).animate().fadeIn(delay: 700.ms, duration: 700.ms),

                const SizedBox(height: 48),

                // نوار پیشرفت
                SizedBox(
                  width: 160,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      minHeight: 4,
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.amberVivid),
                    ),
                  ),
                ).animate().fadeIn(delay: 900.ms, duration: 700.ms),
              ],
            ),
          ),

          // نسخه پایین
          Positioned(
            bottom: 48,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'نسخه ${AppConstants.appVersion}',
                style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 12, color: Colors.white54),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Particle {
  final double x, y, size, alpha;
  final int duration;
  _Particle({required this.x, required this.y, required this.size, required this.alpha, required this.duration});
  factory _Particle.random(int seed) {
    final r = math.Random(seed);
    return _Particle(
      x: r.nextDouble(),
      y: r.nextDouble(),
      size: r.nextDouble() * 5 + 2,
      alpha: r.nextDouble() * 0.5 + 0.2,
      duration: 3000 + r.nextInt(3000),
    );
  }
}