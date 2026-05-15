import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ------------------------------------------------------------------
  // Brand Colors
  // ------------------------------------------------------------------
  static const Color primaryIndigo   = Color(0xFF3D5AFE);
  static const Color primaryDark     = Color(0xFF1A237E);
  static const Color accentGold      = Color(0xFFFFAB00);
  static const Color approvedGreen   = Color(0xFF00C853);
  static const Color rejectedRed     = Color(0xFFD50000);
  static const Color surfaceDark     = Color(0xFF0D0D1A);
  static const Color cardDark        = Color(0xFF161628);
  static const Color cardDark2       = Color(0xFF1E1E35);
  static const Color surfaceLight    = Color(0xFFF4F6FF);
  static const Color cardLight       = Color(0xFFFFFFFF);

  // ------------------------------------------------------------------
  // Light Theme
  // ------------------------------------------------------------------
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3:  true,
      brightness:    Brightness.light,
      colorScheme:   ColorScheme.fromSeed(
        seedColor:   primaryIndigo,
        brightness:  Brightness.light,
        primary:     primaryIndigo,
        secondary:   accentGold,
        surface:     surfaceLight,
        error:       rejectedRed,
      ),
    );
    return base.copyWith(
      textTheme: GoogleFonts.interTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: surfaceLight,
        foregroundColor: primaryDark,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18, fontWeight: FontWeight.w700,
          color: primaryDark,
        ),
      ),
      cardTheme: CardTheme(
        color:       cardLight,
        elevation:   4,
        shadowColor: primaryIndigo.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled:      true,
        fillColor:   Colors.white,
        border:      OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: primaryIndigo, width: 2),
        ),
        labelStyle:  TextStyle(color: Colors.grey.shade600, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryIndigo,
          foregroundColor: Colors.white,
          minimumSize:     const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
          elevation: 4,
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // Dark Theme
  // ------------------------------------------------------------------
  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness:   Brightness.dark,
      colorScheme:  ColorScheme.fromSeed(
        seedColor:  primaryIndigo,
        brightness: Brightness.dark,
        primary:    primaryIndigo,
        secondary:  accentGold,
        surface:    surfaceDark,
        error:      rejectedRed,
      ),
    );
    return base.copyWith(
      scaffoldBackgroundColor: surfaceDark,
      textTheme: GoogleFonts.interTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        elevation:       0,
        backgroundColor: surfaceDark,
        foregroundColor: Colors.white,
        centerTitle:     true,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white,
        ),
      ),
      cardTheme: CardTheme(
        color:       cardDark,
        elevation:   8,
        shadowColor: Colors.black54,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled:    true,
        fillColor: cardDark2,
        border:    OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   BorderSide(color: Colors.white12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   BorderSide(color: Colors.white24),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: primaryIndigo, width: 2),
        ),
        labelStyle:  TextStyle(color: Colors.white54, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryIndigo,
          foregroundColor: Colors.white,
          minimumSize:     const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
          elevation: 6,
        ),
      ),
    );
  }
}
