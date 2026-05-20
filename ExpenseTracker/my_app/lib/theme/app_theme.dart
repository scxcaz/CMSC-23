import 'package:flutter/material.dart';

class AppTheme {
  // stores the main old money green used for primary actions
  static const Color deepGreen = Color(0xFF12372A);

  // stores the darker green used for text and strong contrast
  static const Color forestGreen = Color(0xFF0B221A);

  // stores the warm gold accent used for premium highlights
  static const Color mutedGold = Color(0xFFC8A45D);

  // stores the soft ivory background used across the app
  static const Color ivory = Color(0xFFF8F3E8);

  // stores the card color for a cleaner layered layout
  static const Color warmWhite = Color(0xFFFFFCF5);

  // stores a muted brown for secondary text
  static const Color softBrown = Color(0xFF6E6254);

  // stores the app-wide light theme
  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: ivory,
      colorScheme: ColorScheme.fromSeed(
        seedColor: deepGreen,
        primary: deepGreen,
        secondary: mutedGold,
        surface: warmWhite,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: ivory,
        foregroundColor: forestGreen,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: forestGreen,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: warmWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: deepGreen.withValues(alpha: 0.08)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: warmWhite,
        labelStyle: const TextStyle(
          color: softBrown,
          fontWeight: FontWeight.w500,
        ),
        prefixStyle: const TextStyle(
          color: forestGreen,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: deepGreen.withValues(alpha: 0.16)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: deepGreen.withValues(alpha: 0.16)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: mutedGold, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: deepGreen,
          foregroundColor: ivory,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: deepGreen,
          side: BorderSide(color: deepGreen.withValues(alpha: 0.35)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: deepGreen,
        foregroundColor: ivory,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: mutedGold.withValues(alpha: 0.18),
        labelStyle: const TextStyle(
          color: forestGreen,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide(color: mutedGold.withValues(alpha: 0.35)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: warmWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        titleTextStyle: const TextStyle(
          color: forestGreen,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        contentTextStyle: const TextStyle(
          color: softBrown,
          fontSize: 15,
          height: 1.35,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: forestGreen,
        contentTextStyle: const TextStyle(
          color: ivory,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dividerTheme: DividerThemeData(
        color: deepGreen.withValues(alpha: 0.10),
        thickness: 1,
      ),
      iconTheme: const IconThemeData(color: deepGreen),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: forestGreen,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        titleLarge: TextStyle(color: forestGreen, fontWeight: FontWeight.w800),
        titleMedium: TextStyle(color: forestGreen, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(color: forestGreen, height: 1.35),
        bodyMedium: TextStyle(color: softBrown, height: 1.35),
        labelLarge: TextStyle(
          color: softBrown,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
