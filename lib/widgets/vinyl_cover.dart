import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../widgets/cover_image.dart';

class VinylCover extends StatefulWidget {
  final String url;
  final double size;
  final bool isPlaying;
  const VinylCover({super.key, required this.url, required this.size, required this.isPlaying});
  @override
  State<VinylCover> createState() => _VinylCoverState();
}

class _VinylCoverState extends State<VinylCover> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.rotate(
          angle: widget.isPlaying ? _controller.value * 2 * math.pi : 0,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 20, offset: const Offset(0, 10)),
              ],
            ),
            child: ClipOval(
              child: CoverImage(url: widget.url, size: widget.size, radius: widget.size / 2),
            ),
          ),
        );
      },
    );
  }
}

class ParticleVisualizer extends StatefulWidget {
  final bool isActive;
  final Color color;
  const ParticleVisualizer({super.key, required this.isActive, required this.color});
  @override
  State<ParticleVisualizer> createState() => _ParticleVisualizerState();
}

class _ParticleVisualizerState extends State<ParticleVisualizer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Particle> _particles = List.generate(30, (i) => Particle.random());

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: ParticlePainter(_particles, _controller.value, widget.isActive, widget.color),
          size: Size.infinite,
        );
      },
    );
  }
}

class Particle {
  double x, y, vx, vy, size;
  Particle.random() : x = math.Random().nextDouble(), y = math.Random().nextDouble(), vx = (math.Random().nextDouble() - 0.5) * 0.01, vy = (math.Random().nextDouble() - 0.5) * 0.01, size = math.Random().nextDouble() * 3 + 1;
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double progress;
  final bool isActive;
  final Color color;
  ParticlePainter(this.particles, this.progress, this.isActive, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      p.x += p.vx * (isActive ? 2 : 0.5);
      p.y += p.vy * (isActive ? 2 : 0.5);
      if (p.x < 0) p.x = 1;
      if (p.x > 1) p.x = 0;
      if (p.y < 0) p.y = 1;
      if (p.y > 1) p.y = 0;
      final paint = Paint()..color = color.withValues(alpha: isActive ? 0.6 : 0.2);
      canvas.drawCircle(Offset(p.x * size.width, p.y * size.height), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) => true;
}