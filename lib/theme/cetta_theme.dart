import 'package:flutter/material.dart';

class CettaColors {
  static const Color light = Color(0xFFF5F5F5);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFF8A2919);
  static const Color surfaceElevated = Color(0xFF722D23);
  static const Color primary = Color(0xFF8A2919);
  static const Color primaryDark = Color(0xFF290602);
  static const Color secondary = Color(0xFFFFBE00);
  static const Color accent = Color(0xFF722D23);
  static const Color border = Color(0xFFCDCDCF);
  static const Color textPrimary = Color(0xFF171719);
  static const Color textSecondary = Color(0xFFCDCDCF);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color blue = Color(0xFF60A5FA);
}

ThemeData buildCettaTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: CettaColors.background,
    colorScheme: const ColorScheme.dark(
      primary: CettaColors.primary,
      secondary: CettaColors.secondary,
      surface: CettaColors.secondary,
      error: CettaColors.error,
      onPrimary: Colors.white,
      onSecondary: CettaColors.background,
      onSurface: CettaColors.textPrimary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: CettaColors.background,
      foregroundColor: CettaColors.textPrimary,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: CettaColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: CettaColors.border, width: 1),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: CettaColors.background,
      hintStyle: const TextStyle(color: CettaColors.textSecondary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50),
        borderSide: const BorderSide(color: CettaColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50),
        borderSide: const BorderSide(color: CettaColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50),
        borderSide: const BorderSide(color: CettaColors.secondary, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: CettaColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: CettaColors.accent,
        side: const BorderSide(color: CettaColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: CettaColors.primary,
      foregroundColor: Colors.white,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: CettaColors.surfaceElevated,
      contentTextStyle: const TextStyle(color: CettaColors.textPrimary),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
