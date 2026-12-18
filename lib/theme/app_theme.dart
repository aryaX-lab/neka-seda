import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const seed = Color(0xFF0E6B5C);
  static const gold = Color(0xFFE8B34B);
  static const magenta = Color(0xFFD4488E);
  static const electric = Color(0xFF2E7CF6);

  static ThemeData build(ColorScheme scheme, {bool amoled = false}) {
    final b = scheme.brightness;
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final text = GoogleFonts.vazirmatnTextTheme(base.textTheme).copyWith(
      displaySmall: GoogleFonts.vazirmatn(fontSize: 40, fontWeight: FontWeight.w900, height: 1.1),
      headlineMedium: GoogleFonts.vazirmatn(fontSize: 30, fontWeight: FontWeight.w800),
      titleLarge: GoogleFonts.vazirmatn(fontSize: 22, fontWeight: FontWeight.w800),
    );
    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: amoled ? Colors.black : (b == Brightness.dark ? const Color(0xFF0B0F0E) : const Color(0xFFFAF7F0)),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent, elevation: 0, centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        color: b == Brightness.dark ? const Color(0xFF141A18) : Colors.white,
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: amoled ? Colors.black : scheme.surface,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll(const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: scheme.primary, thumbColor: scheme.primary,
        trackHeight: 6, overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ColorScheme fallback(Brightness b) => ColorScheme.fromSeed(seedColor: seed, brightness: b);

  static LinearGradient hero(ColorScheme s) => LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [seed, s.primary, gold, magenta],
        stops: const [0, .45, .8, 1],
      );

  static LinearGradient heroGradient(ColorScheme s) => hero(s);
}