import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const seed = Color(0xFF0E6B5C);
  static const gold = Color(0xFFE8B34B);

  static ThemeData _base(Brightness b, {bool amoled = false}) {
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: b);
    final base = ThemeData(useMaterial3: true, brightness: b, colorScheme: scheme);
    return base.copyWith(
      textTheme: GoogleFonts.vazirmatnTextTheme(base.textTheme),
      scaffoldBackgroundColor: amoled ? Colors.black : (b == Brightness.dark ? const Color(0xFF0B0F0E) : null),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.vazirmatn(
            fontSize: 22, fontWeight: FontWeight.w800,
            color: b == Brightness.dark ? Colors.white : Colors.black87),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: b == Brightness.dark ? const Color(0xFF151B19) : Colors.white,
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
    );
  }

  static ThemeData get lightTheme => _base(Brightness.light);
  static ThemeData get darkTheme => _base(Brightness.dark);
  static ThemeData get amoledTheme => _base(Brightness.dark, amoled: true);

  static LinearGradient heroGradient(ColorScheme s) => LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [seed, s.primary, gold],
      );
}