import 'package:flutter/material.dart';

abstract final class AppPalette {
  static const background = Color(0xFF000000); // Pure OLED black
  static const surface = Color(0xFF0C0C0D);    // Lighter black/very dark gray
  static const surfaceRaised = Color(0xFF161618); // Elevated card/container
  static const surfaceHover = Color(0xFF202024);  // Hover state
  static const border = Color(0xFF252528);       // Subtle neutral border
  static const borderStrong = Color(0xFF333337); // Strong border
  static const text = Color(0xFFEEEEEE);         // Off-white text
  static const textMuted = Color(0xFF9E9E9E);    // Muted gray text
  static const textFaint = Color(0xFF616161);    // Faint gray text
  static const blue = Color(0xFF007AFF);         // Antigravity electric blue
  static const blueSoft = Color(0xFF409CFF);     // Soft accent blue
  static const green = Color(0xFF30D158);
  static const greenDark = Color(0xFF1E7036);
  static const purple = Color(0xFFBF5AF2);
  static const amber = Color(0xFFFF9F0A);
  static const red = Color(0xFFFF453A);
  static const cyan = Color(0xFF64D2FF);
}

class AppTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AppPalette.blue,
      secondary: AppPalette.blue,
      surface: AppPalette.surface,
      error: AppPalette.red,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: AppPalette.text,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppPalette.background,
      fontFamily: 'Inter',
      cardTheme: const CardThemeData(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: AppPalette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(6)),
          side: BorderSide(color: AppPalette.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppPalette.surfaceRaised,
        hintStyle: const TextStyle(color: AppPalette.textFaint),
        labelStyle: const TextStyle(color: AppPalette.textMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: AppPalette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: AppPalette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: AppPalette.blue, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 44),
          backgroundColor: AppPalette.blue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          foregroundColor: AppPalette.text,
          side: const BorderSide(color: AppPalette.borderStrong),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppPalette.border),
    );
  }
}

