import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';

/// Custom ThemeExtension providing type-safe, theme-aware semantic colors
@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  final Color cardBackground;
  final Color cardBorder;
  final Color subtleText;
  final Color inputBackground;
  final Color inputBorder;
  final Color badgeBackground;
  final Color badgeText;
  final Color bannerBackground;
  final Color shimmerBase;
  final Color shimmerHighlight;

  const AppThemeExtension({
    required this.cardBackground,
    required this.cardBorder,
    required this.subtleText,
    required this.inputBackground,
    required this.inputBorder,
    required this.badgeBackground,
    required this.badgeText,
    required this.bannerBackground,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  /// Light Mode Preset
  factory AppThemeExtension.light() {
    return const AppThemeExtension(
      cardBackground: AppColors.white,
      cardBorder: AppColors.gray200,
      subtleText: AppColors.gray500,
      inputBackground: AppColors.gray50,
      inputBorder: AppColors.gray300,
      badgeBackground: AppColors.gray100,
      badgeText: AppColors.gray700,
      bannerBackground: AppColors.primary50,
      shimmerBase: AppColors.gray200,
      shimmerHighlight: AppColors.gray100,
    );
  }

  /// Dark Mode Preset
  factory AppThemeExtension.dark() {
    return const AppThemeExtension(
      cardBackground: AppColors.gray900,
      cardBorder: AppColors.gray800,
      subtleText: AppColors.gray400,
      inputBackground: AppColors.gray800,
      inputBorder: AppColors.gray700,
      badgeBackground: AppColors.gray800,
      badgeText: AppColors.gray200,
      bannerBackground: AppColors.gray900,
      shimmerBase: AppColors.gray800,
      shimmerHighlight: AppColors.gray700,
    );
  }

  @override
  AppThemeExtension copyWith({
    Color? cardBackground,
    Color? cardBorder,
    Color? subtleText,
    Color? inputBackground,
    Color? inputBorder,
    Color? badgeBackground,
    Color? badgeText,
    Color? bannerBackground,
    Color? shimmerBase,
    Color? shimmerHighlight,
  }) {
    return AppThemeExtension(
      cardBackground: cardBackground ?? this.cardBackground,
      cardBorder: cardBorder ?? this.cardBorder,
      subtleText: subtleText ?? this.subtleText,
      inputBackground: inputBackground ?? this.inputBackground,
      inputBorder: inputBorder ?? this.inputBorder,
      badgeBackground: badgeBackground ?? this.badgeBackground,
      badgeText: badgeText ?? this.badgeText,
      bannerBackground: bannerBackground ?? this.bannerBackground,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      subtleText: Color.lerp(subtleText, other.subtleText, t)!,
      inputBackground: Color.lerp(inputBackground, other.inputBackground, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      badgeBackground: Color.lerp(badgeBackground, other.badgeBackground, t)!,
      badgeText: Color.lerp(badgeText, other.badgeText, t)!,
      bannerBackground: Color.lerp(bannerBackground, other.bannerBackground, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight: Color.lerp(shimmerHighlight, other.shimmerHighlight, t)!,
    );
  }
}

/// Convenience BuildContext extension for effortless design token access
extension AppThemeContext on BuildContext {
  AppThemeExtension get appTheme =>
      Theme.of(this).extension<AppThemeExtension>() ?? AppThemeExtension.light();
}
