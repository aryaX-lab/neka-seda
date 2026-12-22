import 'dart:math' as math;
import 'package:flutter/material.dart';

/// ویژوالایزر واکنش‌گرا به پخش (نوار / موج / آینه)
class SpectrumVisualizer extends StatefulWidget {
  final bool active;
  final Color color;
  final double height;
  final double progress;
  final int mode;
  const SpectrumVisualizer({super.key, required this.active, required this.color, this.height = 56, this.progress = 0, this.mode = 0});
  @override
  State<SpectrumVisualizer> createState() => _SpectrumVisualizerState();
}

class _SpectrumVisualizerState extends State<SpectrumVisualizer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();
  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        child: AnimatedBuilder(
          animation: _c,
          builder: (c, _) => CustomPaint(
            painter: _Painter(_c.value, widget.active, widget.color, widget.progress, widget.mode),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _Painter extends CustomPainter {
  final double t; final bool active; final Color color; final double progress; final int mode;
  _Painter(this.t, this.active, this.color, this.progress, this.mode);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color..style = PaintingStyle.fill..strokeCap = StrokeCap.round;
    const n = 32;
    final w = size.width / n;
    // انرژی کلی همگام با پیشرفت پخش
    final energy = active ? (0.65 + 0.35 * math.sin(progress * math.pi * 6)) : 0.12;
    for (var i = 0; i < n; i++) {
      final seed = math.sin(i * 12.9898) * 43758.5453;
      final r = seed - seed.floorToDouble();
      final amp = active
          ? (0.25 + 0.75 * (0.5 + 0.5 * math.sin(t * 2 * math.pi * (0.7 + r) + i * 0.55))) * energy
          : 0.12;
      final h = size.height * amp.clamp(0.05, 1.0);
      final x = i * w + w / 2;
      if (mode == 1) {
        final y = size.height / 2 + math.sin(i * .45 + t * 2 * math.pi) * (size.height / 2.3) * (active ? 1 : .2);
        canvas.drawCircle(Offset(x, y), 2.0, p);
      } else if (mode == 2) {
        final half = h / 2;
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - w * .28, size.height / 2 - half, w * .56, half), Radius.circular(w)), p);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - w * .28, size.height / 2, w * .56, half), Radius.circular(w)), p);
      } else {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - w * .3, (size.height - h) / 2, w * .6, h), Radius.circular(w)), p);
      }
    }
  }

  @override
  bool shouldRepaint(_Painter o) => o.t != t || o.active != active || o.color != color || o.mode != mode || o.progress != progress;
}