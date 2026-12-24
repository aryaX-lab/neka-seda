import 'package:flutter/material.dart';
import 'mazani_colors.dart';

class AppTheme {
  static const teal = MazaniColors.forest;
  static const tealDeep = MazaniColors.forestDeep;
  static const tealDark = Color(0xFF064E3B);
  static const gold = MazaniColors.gold;
  static const amberVivid = MazaniColors.goldLight;
  static const goldLight = Color(0xFFFDE68A);
  static const cream = MazaniColors.mist;
  static const ember = MazaniColors.shoori;
  static const moss = Color(0xFF7FB069);
  static const orchid = Color(0xFFB57EDC);
  static const lagoon = MazaniColors.caspian;
  static const electric = MazaniColors.caspianDeep;
  static const success = MazaniColors.success;
  static const warning = MazaniColors.warning;
  static const danger = MazaniColors.danger;
  static const info = MazaniColors.info;
  static const bg = MazaniColors.deepNight;
  static const surface = MazaniColors.slate;
  static const card = MazaniColors.slateLight;
  static const scrim = Color(0xCC040A09);
  static const chart = [amberVivid, lagoon, ember, moss, orchid, electric, info, warning];

  static ThemeData build(ColorScheme scheme, {bool amoled = false}) {
    final dark = scheme.brightness == Brightness.dark;
    final onSurf = dark ? MazaniColors.mist : const Color(0xFF0F172A);
    final muted = dark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
    final cs = ColorScheme.fromSeed(seedColor: teal, brightness: scheme.brightness).copyWith(
      primary: teal,
      onPrimary: Colors.white,
      primaryContainer: tealDark,
      onPrimaryContainer: goldLight,
      secondary: gold,
      onSecondary: const Color(0xFF1A1206),
      secondaryContainer: goldLight,
      onSecondaryContainer: const Color(0xFF1A1206),
      tertiary: lagoon,
      error: danger,
      surface: amoled ? Colors.black : (dark ? surface : MazaniColors.mist),
      onSurface: onSurf,
      onSurfaceVariant: muted,
      surfaceContainerHighest: amoled ? const Color(0xFF101010) : (dark ? card : Colors.white),
      outlineVariant: dark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
    );
    final base = ThemeData(useMaterial3: true, colorScheme: cs);
    const disp = 'Lalezar';
    const body = 'Vazirmatn';
    final tt = base.textTheme.copyWith(
      displayLarge: TextStyle(fontFamily: disp, fontSize: 64, height: 1.0, fontWeight: FontWeight.w900, color: onSurf),
      displayMedium: TextStyle(fontFamily: disp, fontSize: 48, height: 1.1, fontWeight: FontWeight.w900, color: onSurf),
      displaySmall: TextStyle(fontFamily: disp, fontSize: 36, height: 1.15, fontWeight: FontWeight.w900, color: onSurf),
      headlineMedium: TextStyle(fontFamily: disp, fontSize: 32, fontWeight: FontWeight.w700, color: onSurf),
      headlineSmall: TextStyle(fontFamily: disp, fontSize: 26, fontWeight: FontWeight.w700, color: onSurf),
      titleLarge: TextStyle(fontFamily: body, fontSize: 22, fontWeight: FontWeight.w900, color: onSurf),
      titleMedium: TextStyle(fontFamily: body, fontSize: 17, fontWeight: FontWeight.w700, color: onSurf),
      bodyLarge: TextStyle(fontFamily: body, fontSize: 15.5, color: onSurf),
      bodyMedium: TextStyle(fontFamily: body, fontSize: 14, color: onSurf),
      bodySmall: TextStyle(fontFamily: body, fontSize: 12.5, color: muted),
      labelLarge: TextStyle(fontFamily: body, fontSize: 14, fontWeight: FontWeight.w800, color: onSurf),
    );
    return base.copyWith(
      textTheme: tt,
      scaffoldBackgroundColor: amoled ? Colors.black : (dark ? bg : MazaniColors.mist),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: amberVivid),
        actionsIconTheme: const IconThemeData(color: amberVivid),
        titleTextStyle: const TextStyle(fontFamily: disp, fontSize: 28, fontWeight: FontWeight.w900, color: amberVivid),
      ),
      listTileTheme: ListTileThemeData(textColor: onSurf, iconColor: amberVivid, titleTextStyle: tt.titleMedium, subtitleTextStyle: tt.bodyMedium?.copyWith(color: muted)),
      dividerColor: dark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
      cardTheme: CardThemeData(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)), color: dark ? card : Colors.white),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: teal, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16), textStyle: const TextStyle(fontFamily: body, fontWeight: FontWeight.w800))),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(foregroundColor: amberVivid, side: const BorderSide(color: amberVivid, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)))),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: dark ? const Color(0xFF1E293B) : Colors.white, labelStyle: TextStyle(color: muted), hintStyle: TextStyle(color: muted), prefixIconColor: amberVivid, border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: dark ? const Color(0xFF334155) : const Color(0xFFCBD5E1))), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: dark ? const Color(0xFF334155) : const Color(0xFFCBD5E1))), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: amberVivid, width: 1.8))),
      segmentedButtonTheme: SegmentedButtonThemeData(style: ButtonStyle(backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? teal : Colors.transparent), foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : onSurf), side: WidgetStatePropertyAll(BorderSide(color: dark ? const Color(0xFF334155) : const Color(0xFFCBD5E1))), shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))))),
      switchTheme: SwitchThemeData(thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : const Color(0xFF94A3B8)), trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? teal : const Color(0xFF334155)), trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent)),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: amoled ? Colors.black : (dark ? const Color(0xFF0B1220) : Colors.white), indicatorColor: teal, elevation: 0, iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? Colors.white : muted)), labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(fontFamily: body, fontSize: 12, fontWeight: FontWeight.w700, color: s.contains(WidgetState.selected) ? onSurf : muted))),
      sliderTheme: SliderThemeData(activeTrackColor: amberVivid, inactiveTrackColor: dark ? const Color(0xFF334155) : const Color(0xFFE2E8F0), thumbColor: amberVivid, overlayColor: amberVivid.withValues(alpha: .16), trackHeight: 5),
      snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: tealDeep, contentTextStyle: const TextStyle(fontFamily: body, color: Colors.white), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: amberVivid),
      chipTheme: ChipThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), side: BorderSide(color: dark ? const Color(0xFF334155) : const Color(0xFFCBD5E1))),
    );
  }

  static ColorScheme fallback(Brightness b) => ColorScheme.fromSeed(seedColor: teal, brightness: b);
  static LinearGradient hero(ColorScheme s) => const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [tealDeep, teal, lagoon, amberVivid], stops: [0, .38, .68, 1]);
  static LinearGradient aurora(ColorScheme s) => const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [tealDeep, teal, amberVivid, goldLight], stops: [0, .45, .82, 1]);
}