import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static const neon = Color(0xFF39FF88);
  static const ink = Color(0xFF060908);
  static const panel = Color(0xFF101614);
  static const panelHigh = Color(0xFF18201D);
  static const text = Color(0xFFEAF3EE);
  static const muted = Color(0xFF97A49E);
  static const danger = Color(0xFFFF5D5D);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: neon,
      brightness: Brightness.light,
      surface: const Color(0xFFFFFFFF),
      primary: const Color(0xFF067A3D),
      error: danger,
    );

    return _base(
      scheme: scheme,
      scaffold: const Color(0xFFF6F8F7),
      appBarBackground: Colors.white,
      appBarForeground: const Color(0xFF111715),
      inputFill: const Color(0xFFEAF0ED),
      navBackground: Colors.white,
      textColor: const Color(0xFF111715),
      mutedColor: const Color(0xFF607068),
    );
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: neon,
      brightness: Brightness.dark,
      surface: panel,
      primary: neon,
      error: danger,
    );

    return _base(
      scheme: scheme,
      scaffold: ink,
      appBarBackground: ink,
      appBarForeground: text,
      inputFill: panelHigh,
      navBackground: panel,
      textColor: text,
      mutedColor: muted,
    );
  }

  static ThemeData _base({
    required ColorScheme scheme,
    required Color scaffold,
    required Color appBarBackground,
    required Color appBarForeground,
    required Color inputFill,
    required Color navBackground,
    required Color textColor,
    required Color mutedColor,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      scaffoldBackgroundColor: scaffold,
      colorScheme: scheme,
      fontFamily: 'Roboto',
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: appBarBackground,
        foregroundColor: appBarForeground,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: neon, width: 1.3),
        ),
        errorMaxLines: 2,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBackground,
        indicatorColor: neon.withValues(alpha: .16),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: neon,
          foregroundColor: Colors.black,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      textTheme: TextTheme(
        headlineMedium:
            TextStyle(fontWeight: FontWeight.w900, color: textColor),
        titleLarge: TextStyle(fontWeight: FontWeight.w800, color: textColor),
        titleMedium: TextStyle(fontWeight: FontWeight.w800, color: textColor),
        bodyMedium: TextStyle(color: textColor),
        bodySmall: TextStyle(color: mutedColor),
      ),
    );
  }
}
