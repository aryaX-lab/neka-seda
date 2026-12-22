import 'package:flutter/services.dart';

class Haptics {
  static void light() => HapticFeedback.lightImpact();
  static void medium() => HapticFeedback.mediumImpact();
  static void heavy() => HapticFeedback.heavyImpact();
  static void selection() => HapticFeedback.selectionClick();
  static void success() => HapticFeedback.vibrate();
  
  // الگوی خاص برای favorite (موج)
  static Future<void> favorite() async {
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 50));
    await HapticFeedback.mediumImpact();
  }
  
  // الگوی خاص برای play/pause
  static Future<void> playPause() async {
    await HapticFeedback.mediumImpact();
  }
}