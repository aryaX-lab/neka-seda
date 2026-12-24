import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

class GestureService {
  static StreamSubscription? _accelSub;
  static Function(String)? onShake;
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