import 'package:flutter/material.dart';

/// Design tokens for Clever Serve across light and dark Material 3 themes.
abstract final class AppColors {
  // Brand Palette
  static const Color primary = Color(0xFF1819FF);
  static const Color primaryDarkMode = Color(0xFF6B73FF);
  static const Color primaryContainerLight = Color(0xFFEEF0FF);
  static const Color primaryContainerDark = Color(0xFF1F2366);

  // Light Surface & Neutrals
  static const Color backgroundLight = Color(0xFFF9FAFB); // Gray-50
  static const Color surfaceLight = Color(0xFFFFFFFF); // Pure White
  static const Color surfaceContainerLight = Color(0xFFF3F4F6); // Gray-100
  static const Color borderLight = Color(0xFFE5E7EB); // Gray-200
  static const Color textPrimaryLight = Color(0xFF1F2937); // Gray-800 (Figma primary slate)
  static const Color textSecondaryLight = Color(0xFF6B7280); // Gray-500
  static const Color textMutedLight = Color(0xFF9CA3AF); // Gray-400

  // Dark Surface & Neutrals
  static const Color backgroundDark = Color(0xFF0E1017);
  static const Color surfaceDark = Color(0xFF171A24);
  static const Color surfaceContainerDark = Color(0xFF202432);
  static const Color borderDark = Color(0xFF2D3345);
  static const Color textPrimaryDark = Color(0xFFF4F6FA);
  static const Color textSecondaryDark = Color(0xFFA7B0C2);
  static const Color textMutedDark = Color(0xFF737C91);

  // Semantic Colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFECFDF5);
  static const Color successDark = Color(0xFF0E2E24);

  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEF2F2);
  static const Color errorDark = Color(0xFF331418);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFFFBEB);

  // Hospitality Accents
  static const Color accentGold = Color(0xFFD4AF37);
  static const Color accentBurgundy = Color(0xFF9B111E);
  static const Color accentNavy = Color(0xFF1A1A40);
}
