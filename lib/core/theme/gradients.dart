import 'package:flutter/material.dart';

class AppGradients {
  static const mesh = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF022C22),
      Color(0xFF0F172A),
      Color(0xFF0B3B2E),
      Color(0xFF1A1206),
    ],
    stops: [0, .4, .7, 1],
  );
  
  static const aurora = RadialGradient(
    center: Alignment(-.6, -.7),
    radius: 1.2,
    colors: [
      Color(0x66047857),
      Color(0x33D97706),
      Color(0x000F172A),
    ],
  );
  
  static const gold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF59E0B), Color(0xFFD97706), Color(0xFFFF6B35)],
  );
  
  static const caspian = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF0EA5E9), Color(0xFF1E40AF)],
  );
  
  // ۲۰۲۷
  static const aurora2027 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF06B6D4), Color(0xFF8B5CF6), Color(0xFFEC4899)],
    stops: [0, 0.5, 1],
  );
  
  static const sunset2027 = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF59E0B), Color(0xFFEF4444), Color(0xFF8B5CF6)],
  );
  
  static const forest2027 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF10B981), Color(0xFF047857), Color(0xFF022C22)],
  );
  
  static const ocean2027 = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF3B82F6), Color(0xFF1E40AF), Color(0xFF0F172A)],
  );
}