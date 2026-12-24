import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

class GestureService {
  static StreamSubscription? _accelSub;
  static Function()? onShuffle;
  static DateTime? _lastShake;

  static void startListening() {
    _accelSub = accelerometerEventStream().listen((event) {
      final force = math.sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      if (force > 15) {
        final now = DateTime.now();
        if (_lastShake == null || now.difference(_lastShake!) > const Duration(seconds: 2)) {
          _lastShake = now;
          onShuffle?.call();
        }
      }
    });
  }

  static void stopListening() {
    _accelSub?.cancel();
  }
}

class SwipeGestureDetector extends StatelessWidget {
  final Widget child;
  final VoidCallback? onSwipeLeft;
  final VoidCallback? onSwipeRight;
  final VoidCallback? onSwipeUp;
  final VoidCallback? onSwipeDown;
  const SwipeGestureDetector({super.key, required this.child, this.onSwipeLeft, this.onSwipeRight, this.onSwipeUp, this.onSwipeDown});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.velocity.pixelsPerSecond.dx > 500) {
          onSwipeRight?.call();
        } else if (details.velocity.pixelsPerSecond.dx < -500) {
          onSwipeLeft?.call();
        }
      },
      onVerticalDragEnd: (details) {
        if (details.velocity.pixelsPerSecond.dy > 500) {
          onSwipeDown?.call();
        } else if (details.velocity.pixelsPerSecond.dy < -500) {
          onSwipeUp?.call();
        }
      },
      child: child,
    );
  }
}

class ProximityService {
  static const _channel = MethodChannel('neka/proximity');
  static Function(double)? onProximity;

  static void startListening() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'proximity') {
        final value = call.arguments as double;
        onProximity?.call(value);
      }
    });
  }
}

class VoiceService {
  static const _channel = MethodChannel('neka/voice');
  static Function(String)? onCommand;

  static void startListening() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'command') {
        final cmd = call.arguments as String;
        onCommand?.call(cmd);
      }
    });
  }

  static Future<void> trigger() async {
    await _channel.invokeMethod('startListening');
  }
}