// Centralised theme and colour palette for the entire app.
// Import AppTheme anywhere you need a consistent colour or text style.
import 'package:flutter/material.dart';

class AppTheme {
  // ── Brand / status colours ──────────────────────────────
  static const Color primaryColor = Color(0xFF1A1A2E); // dark navy card background
  static const Color accentColor  = Color(0xFF4FC3F7); // sky-blue highlight
  static const Color fullColor    = Color(0xFFE74C3C); // red  — bin ≥ 80 %
  static const Color fillingColor = Color(0xFFF39C12); // amber — bin 50–79 %
  static const Color emptyColor   = Color(0xFF27AE60); // green — bin < 50 %

  // ── Dark theme (default) ─────────────────────────────────
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0F0F1A), // near-black page bg
    primaryColor: primaryColor,
    colorScheme: const ColorScheme.dark(
      primary: accentColor,
      secondary: primaryColor,
      surface: Color(0xFF1A1A2E),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1A1A2E),
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
    // Cards use a subtle border instead of elevation shadows
    cardTheme: CardThemeData(
      color: const Color(0xFF1A1A2E),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.white.withOpacity(0.08)),
      ),
    ),
    textTheme: const TextTheme(
      titleLarge:  TextStyle(color: Colors.white,   fontSize: 20, fontWeight: FontWeight.bold),
      titleMedium: TextStyle(color: Colors.white,   fontSize: 16, fontWeight: FontWeight.w600),
      bodyMedium:  TextStyle(color: Colors.white70, fontSize: 14),
      bodySmall:   TextStyle(color: Colors.white54, fontSize: 12),
    ),
  );

  // ── Light theme (available, not active by default) ────────
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF4F6FB),
    primaryColor: primaryColor,
    colorScheme: const ColorScheme.light(
      primary: primaryColor,
      secondary: accentColor,
      surface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1A1A2E),
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
    ),
  );
}
