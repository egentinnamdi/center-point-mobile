import 'package:flutter/material.dart';

/// Center Point Design System color tokens verified from Figma (`1:2` & `1:3`).
abstract final class AppColors {
  // Brand Palette
  static const Color brandNavy = Color(0xFF15193B);
  static const Color deepDark = Color(0xFF0E1028);
  static const Color navyCard = Color(0xFF262B5E);
  static const Color primaryOrange = Color(0xFFFF6B2C);
  static const Color warmPeachTint = Color(0xFFFFE3D4);
  static const Color warmSurfaceTint = Color(0xFFFFF8F4);

  // Neutral Surfaces & Borders
  static const Color canvas = Color(0xFFF5F4F1);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE4E4EA);
  static const Color borderSubtle = Color(0xFFEFEEF3);

  // Text Hierarchy
  static const Color headingPrimary = Color(0xFF15193B);
  static const Color textPrimary = Color(0xFF0E1028);
  static const Color textSecondary = Color(0xFF6B6F8A);
  static const Color textMuted = Color(0xFF8A8EB0);
  static const Color textOnDarkMuted = Color(0xFFA7AAC8);
  static const Color textOnDarkSubtle = Color(0xFFC9CCE8);

  // Semantic Status Tokens
  static const Color success = Color(0xFF12A150);
  static const Color successBg = Color(0xFFE3F6EB);

  static const Color warning = Color(0xFFB7791F);
  static const Color warningAccent = Color(0xFFF5A524);
  static const Color warningBg = Color(0xFFFFF4DE);

  static const Color danger = Color(0xFFE5484D);
  static const Color dangerBg = Color(0xFFFDE8E8);

  static const Color info = Color(0xFF3B5BDB);
  static const Color infoBg = Color(0xFFE7ECFC);
}
