import 'package:flutter/material.dart';

/// Atomic Design System Colors (Brand, Neutral, Semantic palettes)
abstract class AppColors {
  // Brand Primary Palette
  static const Color primary50 = Color(0xFFEEF2FF);
  static const Color primary100 = Color(0xFFE0E7FF);
  static const Color primary200 = Color(0xFFC7D2FE);
  static const Color primary500 = Color(0xFF6366F1); // Brand Primary (Indigo)
  static const Color primary600 = Color(0xFF4F46E5);
  static const Color primary700 = Color(0xFF4338CA);
  static const Color primary900 = Color(0xFF312E81);

  // Secondary Palette (Teal Accent)
  static const Color secondary500 = Color(0xFF14B8A6);
  static const Color secondary600 = Color(0xFF0D9488);

  // Neutral Palette (Light & Dark surfaces)
  static const Color white = Color(0xFFFFFFFF);
  static const Color gray50 = Color(0xFFF9FAFB);
  static const Color gray100 = Color(0xFFF3F4F6);
  static const Color gray200 = Color(0xFFE5E7EB);
  static const Color gray300 = Color(0xFFD1D5DB);
  static const Color gray400 = Color(0xFF9CA3AF);
  static const Color gray500 = Color(0xFF6B7280);
  static const Color gray600 = Color(0xFF4B5563);
  static const Color gray700 = Color(0xFF374151);
  static const Color gray800 = Color(0xFF1F2937);
  static const Color gray900 = Color(0xFF111827);
  static const Color gray950 = Color(0xFF030712);

  // Semantic Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color successBg = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBg = Color(0xFFFFFBEB);
  static const Color error = Color(0xFFEF4444);
  static const Color errorBg = Color(0xFFFEF2F2);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoBg = Color(0xFFEFF6FF);

  // Source Origin Indicators
  static const Color ramCacheColor = Color(0xFFD97706);
  static const Color diskDbColor = Color(0xFF7C3AED);
  static const Color cloudApiColor = Color(0xFF2563EB);
}
