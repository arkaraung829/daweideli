import 'package:flutter/material.dart';

/// DaweiDeli blue/white theme — matches design/mockups.html.
class AppColors {
  static const primary = Color(0xFF1976D2);
  static const primaryDark = Color(0xFF0D47A1);
  static const accent = Color(0xFF2979FF);
  static const success = Color(0xFF2E9E5B); // pickup pin (A)
  static const danger = Color(0xFFE5484D); // drop-off pin (B)
  static const bg = Color(0xFFF3F7FC);
  static const text = Color(0xFF13233A);
  static const muted = Color(0xFF5A6B82);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    secondary: AppColors.accent,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    fontFamily: 'NotoSansMyanmar', // bundle in Phase 1; falls back to system
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        minimumSize: const Size.fromHeight(52),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}
