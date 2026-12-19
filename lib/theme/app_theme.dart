import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const teal = Color(0xFF0E6B5C);
  static const tealDark = Color(0xFF083D34);
  static const gold = Color(0xFFE8B34B);
  static const goldLight = Color(0xFFF5D98C);
  static const cream = Color(0xFFF5E6C8);
  static const bg = Color(0xFF0B0F0E);
  static const card = Color(0xFF141A18);
  static const electric = Color(0xFF2E7CF6);
  static const magenta = Color(0xFFD4488E);
  static const amber = Color(0xFFF2A93B);
  static const danger = Color(0xFFE5484D);
  static const info = Color(0xFF3AA6DD);

  static ThemeData build(ColorScheme scheme, {bool amoled = false}) {
    final b = scheme.brightness;
    final base = ColorScheme.fromSeed(seedColor: teal, brightness: b);
    final text = GoogleFonts.vazirmatnTextTheme().copyWith(
      displaySmall: GoogleFonts.lalezar(fontSize: 40, height: 1.1),
      headlineMedium: GoogleFonts.lalezar(fontSize: 30),
      titleLarge: GoogleFonts.vazirmatn(fontSize: 22, fontWeight: FontWeight.w800),
      titleMedium: GoogleFonts.vazirmatn(fontSize: 18, fontWeight: FontWeight.w700),
      bodyLarge: GoogleFonts.vazirmatn(fontSize: 16),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: base.copyWith(
        primary: teal,
        onPrimary: Colors.white,
        primaryContainer: tealDark,
        secondary: gold,
        onSecondary: Colors.black,
        secondaryContainer: goldLight,
        tertiary: cream,
        surface: amoled ? Colors.black : (b == Brightness.dark ? bg : const Color(0xFFFAF7F0)),
        surfaceContainerHighest: amoled ? const Color(0xFF151515) : (b == Brightness.dark ? card : Colors.white),
      ),
      textTheme: text,
      scaffoldBackgroundColor: amoled ? Colors.black : (b == Brightness.dark ? bg : const Color(0xFFFAF7F0)),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(color: b == Brightness.dark ? Colors.white : Colors.black87),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        color: b == Brightness.dark ? card : Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: teal,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: amoled ? Colors.black : base.surface,
        indicatorColor: teal.withValues(alpha: 0.3),
        labelTextStyle: const WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: gold,
        inactiveTrackColor: Colors.white24,
        thumbColor: gold,
        trackHeight: 4,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ColorScheme fallback(Brightness b) => ColorScheme.fromSeed(seedColor: teal, brightness: b);

  static LinearGradient hero(ColorScheme s) => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [tealDark, teal, gold, goldLight],
        stops: [0, 0.4, 0.75, 1],
      );
}