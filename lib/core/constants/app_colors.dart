
import 'package:flutter/material.dart';
class AppColors {
  // Primary
  static const Color primary = Color(0xFF53E88B);
  static const Color primaryDark = Color(0xFF15BE77);

  // Secondary
  static const Color secondary = Color(0xFFFF1D1D);

  // Accent
  static const Color accent = Color(0xFFDA6317);
  static const Color accentYellow = Color(0xFFFEAD1D);

  // Neutrals - Light Mode
  static const Color backgroundLight = Color(0xFFFEFEFF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF09051C);
  static const Color textSecondaryLight = Color(0xFF3B3B3B);
  static const Color textTertiaryLight = Color(0xFF8D92A3);
  static const Color borderLight = Color(0xFFF4F4F4);

  // Neutrals - Dark Mode
  static const Color backgroundDark = Color(0xFF0D0D0D);
  static const Color surfaceDark = Color(0xFF252525);
  static const Color textPrimaryDark = Color(0xFFFEFEFF);
  static const Color textSecondaryDark = Color(0xFFE0E0E0);
  static const Color textTertiaryDark = Color(0xFF8D92A3);
  static const Color borderDark = Color(0xFF3B3B3B);

  // Status
  static const Color success = Color(0xFF53E88B);
  static const Color error = Color(0xFFFF1D1D);
  static const Color warning = Color(0xFFFEAD1D);
  static const Color info = Color(0xFF4A90E2);

  // Special
  static const Color rating = Color(0xFFFEAD1D);
  static const Color discount = Color(0xFFFF1D1D);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF53E88B), Color(0xFF15BE77)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF252525), Color(0xFF0D0D0D)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
