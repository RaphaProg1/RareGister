import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static const neon = Color(0xFF39F58A);
  static const ink = Color(0xFF09090B);
  static const panel = Color(0xFF141416);
  static const panelHigh = Color(0xFF19191C);
  static const text = Color(0xFFF4F4F5);
  static const muted = Color(0xFFA1A1AA);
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
      scaffold: const Color(0xFFF8F8FA),
      appBarBackground: Colors.white,
      appBarForeground: const Color(0xFF18181B),
      inputFill: const Color(0xFFFFFFFF),
      navBackground: Colors.white,
      textColor: const Color(0xFF18181B),
      mutedColor: const Color(0xFF71717A),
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
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 56,
        backgroundColor: appBarBackground,
        foregroundColor: appBarForeground,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: inputFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: (scheme.brightness == Brightness.dark ? const Color(0xFF303036) : const Color(0xFFDADAE0))),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: (scheme.brightness == Brightness.dark ? const Color(0xFF303036) : const Color(0xFFDADAE0))),
        ),
        labelStyle: TextStyle(color: mutedColor, fontSize: 14),
        hintStyle: TextStyle(color: mutedColor, fontSize: 14),
        floatingLabelStyle: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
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
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textColor,
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant.withValues(alpha: .5), thickness: 1),
      floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: scheme.primary, foregroundColor: scheme.onPrimary, elevation: 0),
      textTheme: TextTheme(
        headlineMedium:
            TextStyle(fontWeight: FontWeight.w700, color: textColor),
        titleLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -.6, color: textColor),
        titleMedium: TextStyle(fontWeight: FontWeight.w600, color: textColor),
        bodyMedium: TextStyle(color: textColor, letterSpacing: 0, height: 1.35),
        bodySmall: TextStyle(color: mutedColor),
      ),
    );
  }
}
