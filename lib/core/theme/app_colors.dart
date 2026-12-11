import 'package:flutter/material.dart';

/// Centralized color palette for Klyriva.
/// Premium modern productivity theme with soft lavender/off-white surfaces
/// and deep indigo/violet accents.
class AppColors {
  AppColors._();

  // Background & Surfaces
  static const Color background = Color(0xFFF8F8FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF2F1FA);
  static const Color surfaceElevated = Color(0xFFFFFFFF);

  // Typography
  static const Color textPrimary = Color(0xFF181829);
  static const Color textSecondary = Color(0xFF5F637A);
  static const Color textMuted = Color(0xFF8E92A8);

  // Indigo & Violet Primary Accents
  static const Color primaryAccent = Color(0xFF4F46E5);
  static const Color primaryAccentDark = Color(0xFF3730A3);
  static const Color primaryAccentSubtle = Color(0xFFEEEDFC);

  static const Color accentViolet = Color(0xFF7C3AED);
  static const Color accentVioletSubtle = Color(0xFFF4F0FD);

  // Backward compatibility alias
  static const Color accentPurple = Color(0xFF7C3AED);
  static const Color accentPurpleSubtle = Color(0xFFF4F0FD);

  // Premium brand gradient for primary action card and logo
  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Subtle dark gradient for incognito logo badge
  static const LinearGradient logoBadgeGradient = LinearGradient(
    colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Borders & Dividers
  static const Color border = Color(0xFFE8E7F0);
  static const Color borderSubtle = Color(0xFFF0EFF6);

  // Realistic, natural depth shadow
  static const Color shadow = Color(0x0C181829);
  static const Color shadowMedium = Color(0x18181829);
}
