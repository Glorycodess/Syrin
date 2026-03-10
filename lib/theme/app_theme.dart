import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ── Brand colors ──────────────────────────────────────────────────────────
  // Flutter Green 400 — the Syrin accent
  static Color get accent => Colors.green.shade400; // 0xFF66BB6A

  // ── Backgrounds ───────────────────────────────────────────────────────────
  // Light: warm off-white (not pure white) for the glass/organic feel
  static const Color backgroundLight = Color(0xFFF7F8F6);

  // Dark: near-black with a very slight cool tint — matches the screenshot
  static const Color backgroundDark = Color(0xFF0E0F11);

  // ── Surface / card colors (for glass badges, nav bar, cards) ─────────────
  static const Color surfaceLight = Color(0xFFEEF0EC);
  static const Color surfaceDark  = Color(0xFF1A1C20);

  // ── Text colors ───────────────────────────────────────────────────────────
  static const Color textPrimaryLight   = Color(0xFF0E1012);
  static const Color textPrimaryDark    = Color(0xFFEEEFEF);
  static const Color textSecondaryLight = Color(0xFF6B7075);
  static const Color textSecondaryDark  = Color(0xFF8A8F96);

  // ── Light theme ───────────────────────────────────────────────────────────
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
    );

    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: Brightness.light,
        surface: surfaceLight,
      ),
      scaffoldBackgroundColor: backgroundLight,

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: textPrimaryLight,
          letterSpacing: -0.2,
        ),
        iconTheme: const IconThemeData(color: textPrimaryLight),
      ),

      // Text
      textTheme: base.textTheme.apply(
        displayColor: textPrimaryLight,
        bodyColor: textPrimaryLight,
      ),

      // Cards — glass-friendly: no elevation, rounded
      cardTheme: CardThemeData(
        color: surfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),

      // Input fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceLight,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        hintStyle: const TextStyle(
          color: textSecondaryLight,
          fontWeight: FontWeight.w400,
        ),
      ),

      // Elevated buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            letterSpacing: 0.1,
          ),
          minimumSize: const Size.fromHeight(54),
        ),
      ),

      // Text buttons
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: textSecondaryLight,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),

      // Divider
      dividerColor: const Color(0xFFE0E2DF),
    );
  }

  // ── Dark theme ────────────────────────────────────────────────────────────
  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
    );

    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: Brightness.dark,
        surface: surfaceDark,
      ),
      scaffoldBackgroundColor: backgroundDark,

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: textPrimaryDark,
          letterSpacing: -0.2,
        ),
        iconTheme: const IconThemeData(color: textPrimaryDark),
      ),

      // Text
      textTheme: base.textTheme.apply(
        displayColor: textPrimaryDark,
        bodyColor: textPrimaryDark,
      ),

      // Cards
      cardTheme: CardThemeData(
        color: surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),

      // Input fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceDark,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        hintStyle: const TextStyle(
          color: textSecondaryDark,
          fontWeight: FontWeight.w400,
        ),
      ),

      // Elevated buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            letterSpacing: 0.1,
          ),
          minimumSize: const Size.fromHeight(54),
        ),
      ),

      // Text buttons
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: textSecondaryDark,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),

      // Divider
      dividerColor: const Color(0xFF2A2C30),
    );
  }
}