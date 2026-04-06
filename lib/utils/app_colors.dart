import 'package:flutter/material.dart';

/// SafeSound color palette — matches the teal/green theme from screenshots
class AppColors {
  AppColors._();

  // Primary palette
  static const Color primary = Color(0xFF00BFA5);
  static const Color primaryDark = Color(0xFF00897B);
  static const Color primaryLight = Color(0xFF69F0AE);
  static const Color primaryGradientStart = Color(0xFF00BFA5);
  static const Color primaryGradientEnd = Color(0xFF00E5CC);

  // Accent
  static const Color accent = Color(0xFF2196F3);
  static const Color accentLight = Color(0xFFBBDEFB);

  // SOS / Emergency
  static const Color sosRed = Color(0xFFE53935);
  static const Color sosRedLight = Color(0xFFFFCDD2);
  static const Color sosOrange = Color(0xFFFF6D00);

  // Status
  static const Color safe = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color danger = Color(0xFFE53935);
  static const Color inactive = Color(0xFF9E9E9E);

  // Background
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Dividers & borders
  static const Color divider = Color(0xFFE0E0E0);
  static const Color border = Color(0xFFEEEEEE);

  // Chip/tag backgrounds
  static const Color chipGreen = Color(0xFFE8F5E9);
  static const Color chipBlue = Color(0xFFE3F2FD);
  static const Color chipYellow = Color(0xFFFFF8E1);
  static const Color chipRed = Color(0xFFFFEBEE);

  // Gradient for headers
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryGradientStart, primaryGradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
