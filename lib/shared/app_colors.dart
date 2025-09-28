import 'package:flutter/material.dart';

class AppColors {
  // New palette
  static const Color primary = Color(0xFF6B8E5E); // Sage Green
  static const Color accent = Color(0xFFD46A4C); // Saffron Orange
  static const Color background = Color(0xFFF8F5F2); // Cream White
  static const Color textPrimary = Color(0xFF3E342F); // Charcoal Brown
  static const Color highlight = Color(0xFFE8C594); // Soft Gold

  // Backward-compatible aliases to minimize code churn
  static const Color forestGreen = primary;
  static const Color mediumGreen = primary;
  static const Color lightGreen = primary;
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color lightCream = background;
  static const Color softGreenTint = background;
  static const Color veryLightGreen = Color(0xFFF2EDE7); // soft cream variant
  static const Color textDark = textPrimary;
  static const Color textGray = Color(0xFF6E625B); // earthy gray for secondary text
}
