import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_typography.dart';
import 'app_theme_extension.dart';

abstract class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: AppColors.primary600,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.primary50,
      onPrimaryContainer: AppColors.primary900,
      secondary: AppColors.secondary600,
      onSecondary: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.gray900,
      error: AppColors.error,
      onError: AppColors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      fontFamily: 'Inter',
      fontFamilyFallback: AppTypography.fallbackChain,
      textTheme: AppTypography.forLocale(const Locale('en')).toTextTheme(),
      scaffoldBackgroundColor: AppColors.gray50,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.gray900,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.radiusMd,
          side: BorderSide(color: AppColors.gray200),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
      ),
      extensions: [
        AppThemeExtension.light(),
      ],
    );
  }

  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.primary500,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.primary900,
      onPrimaryContainer: AppColors.primary100,
      secondary: AppColors.secondary500,
      onSecondary: AppColors.gray950,
      surface: AppColors.gray900,
      onSurface: AppColors.gray100,
      error: AppColors.error,
      onError: AppColors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      fontFamily: 'Inter',
      fontFamilyFallback: AppTypography.fallbackChain,
      textTheme: AppTypography.forLocale(const Locale('en')).toTextTheme(),
      scaffoldBackgroundColor: AppColors.gray950,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.gray900,
        foregroundColor: AppColors.gray50,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.gray900,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.radiusMd,
          side: BorderSide(color: AppColors.gray800),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.gray900,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
      ),
      extensions: [
        AppThemeExtension.dark(),
      ],
    );
  }
}
