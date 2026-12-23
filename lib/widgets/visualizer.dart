import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SpectrumVisualizer extends StatefulWidget {
  final bool active;
  final Color color;
  final double height;
  final int mode;
  final int sessionId;
  const SpectrumVisualizer({super.key, required this.active, required this.color, this.height = 56, this.mode = 0, this.sessionId = 0});
  @override
  State<SpectrumVisualizer> createState() => _SpectrumVisualizerState();
}

class _SpectrumVisualizerState extends State<SpectrumVisualizer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();
  StreamSubscription? _sub;
  List<double> _fft = [];

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    try {
      _sub = const EventChannel('neka/visualizer').receiveBroadcastStream(widget.sessionId).listen(
        (d) {
          if (d is List) {
            setState(() {
              _fft = d.map((e) => (e as num).toDouble()).toList();
            });
          }
        },
        onError: (_) {},
      );
    } catch (e) {
      /* channel optional */
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        child: AnimatedBuilder(
          animation: _c,
          builder: (c, _) => CustomPaint(
            painter: _P(_c.value, widget.active, widget.color, widget.mode, _fft),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _P extends CustomPainter {
  final double t;
  final bool active;
  final Color color;
  final int mode;
  final List<double> fft;
  _P(this.t, this.active, this.color, this.mode, this.fft);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;
    const n = 32;
    final w = size.width / n;
    for (var i = 0; i < n; i++) {
      double amp;
      if (fft.isNotEmpty) {
        final v = fft[(i * fft.length ~/ n)].abs() / 128.0;
        amp = v.clamp(0.05, 1.0);
      } else {
        final seed = math.sin(i * 12.9898) * 43758.5453;
        final r = seed - seed.floorToDouble();
        amp = active ? (0.25 + 0.75 * (0.5 + 0.5 * math.sin(t * 2 * math.pi * (0.7 + r) + i * 0.55))) : 0.12;
      }
      final h = size.height * amp;
      final x = i * w + w / 2;
      if (mode == 1) {
        final y = size.height / 2 + math.sin(i * .45 + t * 2 * math.pi) * (size.height / 2.3) * (active ? 1 : .2);
        canvas.drawCircle(Offset(x, y), 2, p);
      } else if (mode == 2) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - w * .28, size.height / 2 - h / 2, w * .56, h / 2), Radius.circular(w)), p);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - w * .28, size.height / 2, w * .56, h / 2), Radius.circular(w)), p);
      } else {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - w * .3, (size.height - h) / 2, w * .6, h), Radius.circular(w)), p);
      }
    }
  }

  @override
  bool shouldRepaint(_P o) => o.t != t || o.active != active || o.color != color || o.mode != mode || o.fft != fft;
}