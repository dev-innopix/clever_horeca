import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized typography helpers inheriting colors from the active ColorScheme.
abstract final class AppTypography {
  static TextTheme buildTextTheme(TextTheme base) {
    return GoogleFonts.figtreeTextTheme(base).copyWith(
      displaySmall: GoogleFonts.figtree(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.2,
      ),
      headlineMedium: GoogleFonts.figtree(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.25,
      ),
      headlineSmall: GoogleFonts.figtree(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.3,
      ),
      titleMedium: GoogleFonts.figtree(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
      ),
      titleSmall: GoogleFonts.figtree(
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: GoogleFonts.figtree(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.figtree(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.45,
      ),
      bodySmall: GoogleFonts.figtree(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        height: 1.4,
      ),
      labelLarge: GoogleFonts.figtree(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.15,
      ),
      labelSmall: GoogleFonts.figtree(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
  }
}
