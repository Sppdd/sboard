import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SBoardTheme {
  SBoardTheme._();

  static const Color primary = Color(0xFF4725F4);
  static const Color primaryLight = Color(0xFF7C64F7);
  static const Color primaryDark = Color(0xFF3118B8);
  static const Color backgroundLight = Color(0xFFF6F5F8);
  static const Color backgroundDark = Color(0xFF131022);

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    // adaptivePlatformDensity shrinks touch targets on desktop/web, keeps
    // comfortable density on mobile — satisfies both M3 and HIG.
    visualDensity: VisualDensity.adaptivePlatformDensity,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      brightness: Brightness.light,
      surface: backgroundLight,
    ),
    scaffoldBackgroundColor: backgroundLight,
    textTheme: GoogleFonts.splineSansTextTheme(),

    // -------------------------------------------------------------------------
    // AppBar
    // M3: no tint when content scrolls under (scrolledUnderElevation: 0).
    // HIG: navigation bar titles use ~17–18 pt semibold (not 22 pt bold).
    // -------------------------------------------------------------------------
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white.withValues(alpha: 0.9),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.splineSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF1E293B),
      ),
      iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
    ),

    // -------------------------------------------------------------------------
    // FilledButton
    // M3: 48 dp minimum height. HIG: 44 pt minimum touch target.
    // minimumSize: Size(0, 50) satisfies both.
    // -------------------------------------------------------------------------
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9999),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: GoogleFonts.splineSans(
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
    ),

    // -------------------------------------------------------------------------
    // TextButton
    // HIG minimum tap target: 44 × 44 pt.
    // -------------------------------------------------------------------------
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: GoogleFonts.splineSans(
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    ),

    // -------------------------------------------------------------------------
    // OutlinedButton (secondary actions)
    // -------------------------------------------------------------------------
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primary,
        minimumSize: const Size(0, 50),
        side: const BorderSide(color: primary, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9999),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: GoogleFonts.splineSans(
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
    ),

    // -------------------------------------------------------------------------
    // Card
    // -------------------------------------------------------------------------
    cardTheme: CardThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 0,
      color: Colors.white,
    ),

    // -------------------------------------------------------------------------
    // BottomNavigationBar (kept for legacy; custom nav widget is used instead)
    // -------------------------------------------------------------------------
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.white.withValues(alpha: 0.95),
      selectedItemColor: primary,
      unselectedItemColor: const Color(0xFF94A3B8),
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: GoogleFonts.splineSans(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
      unselectedLabelStyle: GoogleFonts.splineSans(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    ),

    // -------------------------------------------------------------------------
    // Input fields
    // M3: filled style with tonal container. HIG: rounded rect with clear
    // focus indicator.  Added focused / error border states so users always
    // know which field is active — required by both guidelines.
    // -------------------------------------------------------------------------
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF1F5F9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(
        color: Color(0xFF94A3B8),
        fontSize: 15,
      ),
    ),

    // -------------------------------------------------------------------------
    // Dialog
    // M3: 28 dp corner radius, surface colour, moderate elevation.
    // HIG: 13 pt corner radius on alert dialogs. 16 dp is a good cross-platform
    // compromise for content dialogs.
    // -------------------------------------------------------------------------
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 4,
      backgroundColor: Colors.white,
      titleTextStyle: GoogleFonts.splineSans(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF1E293B),
      ),
      contentTextStyle: GoogleFonts.splineSans(
        fontSize: 15,
        color: const Color(0xFF475569),
      ),
    ),

    // -------------------------------------------------------------------------
    // SnackBar
    // M3: floating, rounded, dark surface.
    // HIG: banners float above content with rounded corners.
    // -------------------------------------------------------------------------
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      backgroundColor: const Color(0xFF1E293B),
      contentTextStyle: GoogleFonts.splineSans(
        color: Colors.white,
        fontSize: 14,
      ),
    ),

    // -------------------------------------------------------------------------
    // Divider
    // -------------------------------------------------------------------------
    dividerTheme: const DividerThemeData(
      color: Color(0xFFE2E8F0),
      thickness: 1,
      space: 1,
    ),

    // -------------------------------------------------------------------------
    // Progress indicator
    // -------------------------------------------------------------------------
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: primary,
    ),
  );
}
