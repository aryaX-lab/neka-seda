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

  static ThemeData build(ColorScheme scheme, {bool amoled = false}) {
    final b = scheme.brightness;
    final dark = b == Brightness.dark;
    final onSurface = dark ? Colors.white : const Color(0xFF1A1A1A);
    final base = ColorScheme.fromSeed(seedColor: teal, brightness: b);

    final text = GoogleFonts.vazirmatnTextTheme().copyWith(
      displaySmall: GoogleFonts.lalezar(fontSize: 40, height: 1.1),
      headlineMedium: GoogleFonts.lalezar(fontSize: 30),
      titleLarge: GoogleFonts.vazirmatn(fontSize: 22, fontWeight: FontWeight.w800),
      titleMedium: GoogleFonts.vazirmatn(fontSize: 18, fontWeight: FontWeight.w700),
      bodyLarge: GoogleFonts.vazirmatn(fontSize: 16),
      bodyMedium: GoogleFonts.vazirmatn(fontSize: 14),
    ).apply(bodyColor: onSurface, displayColor: onSurface);

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: base.copyWith(
        primary: teal,
        onPrimary: Colors.white,
        primaryContainer: tealDark,
        onPrimaryContainer: Colors.white,
        secondary: gold,
        onSecondary: Colors.black,
        secondaryContainer: goldLight,
        onSecondaryContainer: Colors.black,
        tertiary: cream,
        surface: amoled ? Colors.black : (dark ? bg : const Color(0xFFFAF7F0)),
        onSurface: onSurface,
        surfaceContainerHighest: amoled ? const Color(0xFF151515) : (dark ? card : Colors.white),
        onSurfaceVariant: dark ? const Color(0xFFCFD8D3) : const Color(0xFF4A4A4A),
      ),
      textTheme: text,
      scaffoldBackgroundColor: amoled ? Colors.black : (dark ? bg : const Color(0xFFFAF7F0)),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: gold),
        titleTextStyle: text.titleLarge?.copyWith(color: onSurface),
      ),
      listTileTheme: ListTileThemeData(
        textColor: onSurface,
        iconColor: gold,
        titleTextStyle: text.titleMedium?.copyWith(color: onSurface),
        subtitleTextStyle: text.bodyMedium?.copyWith(color: dark ? const Color(0xFFB8C4BE) : const Color(0xFF5A5A5A)),
      ),
      dividerColor: dark ? Colors.white24 : Colors.black12,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        color: dark ? card : Colors.white,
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
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected) ? teal : Colors.transparent),
          foregroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected) ? Colors.white : onSurface),
          side: WidgetStatePropertyAll(BorderSide(color: dark ? Colors.white24 : Colors.black26)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : Colors.grey),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? teal : Colors.grey.shade700),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: amoled ? Colors.black : (dark ? const Color(0xFF101614) : Colors.white),
        indicatorColor: teal,
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? Colors.white : (dark ? Colors.white70 : Colors.black54))),
        labelTextStyle: WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: onSurface)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: gold,
        inactiveTrackColor: Colors.white24,
        thumbColor: gold,
        trackHeight: 4,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tealDark,
        contentTextStyle: const TextStyle(color: Colors.white),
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