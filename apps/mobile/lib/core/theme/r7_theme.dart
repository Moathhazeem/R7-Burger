import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class R7Colors {
  static const brandRed = Color(0xFFD62828);
  static const actionRed = Color(0xFFF54749);
  static const coral = Color(0xFFFF6347);
  static const cream = Color(0xFFFAF3E0);
  static const night = Color(0xFF0D0D0D);
  static const pureWhite = Color(0xFFFFFFFF);
  static const addToCartGreen = Color(0xFF43A047);
  static const successNeon = Color(0xFF00FF37);
  static const ratingGold = Color(0xFFFFC700);
  static const darkSurface = Color(0xFF171717);
  static const darkCard = Color(0xFF1E1E1E);
  static const logoBg = Color(0xFFB83C14);
}

class R7Theme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: R7Colors.cream,
      colorScheme: const ColorScheme.light(
        primary: R7Colors.brandRed,
        secondary: R7Colors.coral,
        surface: R7Colors.pureWhite,
        onSurface: R7Colors.night,
        tertiary: R7Colors.addToCartGreen,
        error: R7Colors.brandRed,
      ),
    );
    final textTheme = GoogleFonts.ibmPlexSansArabicTextTheme(base.textTheme).apply(
      bodyColor: R7Colors.night,
      displayColor: R7Colors.night,
    );
    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: R7Colors.cream,
        foregroundColor: R7Colors.night,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: R7Colors.pureWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: R7Colors.night.withValues(alpha: 0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: R7Colors.night.withValues(alpha: 0.12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: R7Colors.brandRed, width: 1.6),
        ),
      ),
      dividerColor: R7Colors.night.withValues(alpha: 0.08),
    );
  }

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: R7Colors.night,
      colorScheme: const ColorScheme.dark(
        primary: R7Colors.actionRed,
        secondary: R7Colors.coral,
        surface: R7Colors.darkSurface,
        onSurface: R7Colors.cream,
        tertiary: R7Colors.addToCartGreen,
        error: R7Colors.actionRed,
      ),
    );
    final textTheme = GoogleFonts.ibmPlexSansArabicTextTheme(base.textTheme).apply(
      bodyColor: R7Colors.cream,
      displayColor: R7Colors.cream,
    );
    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: R7Colors.night,
        foregroundColor: R7Colors.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1A1A1A),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: R7Colors.actionRed, width: 1.6),
        ),
      ),
      dividerColor: Colors.white.withValues(alpha: 0.1),
    );
  }
}
