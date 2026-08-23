import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';

@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.cardBackground,
    required this.cardBorder,
    required this.subtleText,
    required this.inputBackground,
    required this.inputBorder,
    required this.badgeBackground,
    required this.badgeText,
    required this.surface,
    required this.text,
    required this.primary,
    required this.disabled,
  });

  factory AppThemeExtension.light() {
    return const AppThemeExtension(
      cardBackground: AppColors.white,
      cardBorder: AppColors.gray200,
      subtleText: AppColors.gray500,
      inputBackground: AppColors.gray50,
      inputBorder: AppColors.gray300,
      badgeBackground: AppColors.gray100,
      badgeText: AppColors.gray700,
      surface: AppColors.white,
      text: AppColors.gray900,
      primary: AppColors.primary600,
      disabled: AppColors.gray400,
    );
  }

  factory AppThemeExtension.dark() {
    return const AppThemeExtension(
      cardBackground: AppColors.gray900,
      cardBorder: AppColors.gray800,
      subtleText: AppColors.gray400,
      inputBackground: AppColors.gray800,
      inputBorder: AppColors.gray700,
      badgeBackground: AppColors.gray800,
      badgeText: AppColors.gray200,
      surface: AppColors.gray900,
      text: AppColors.gray100,
      primary: AppColors.primary500,
      disabled: AppColors.gray600,
    );
  }

  final Color cardBackground;
  final Color cardBorder;
  final Color subtleText;
  final Color inputBackground;
  final Color inputBorder;
  final Color badgeBackground;
  final Color badgeText;
  final Color surface;
  final Color text;
  final Color primary;
  final Color disabled;

  @override
  AppThemeExtension copyWith({
    Color? cardBackground,
    Color? cardBorder,
    Color? subtleText,
    Color? inputBackground,
    Color? inputBorder,
    Color? badgeBackground,
    Color? badgeText,
    Color? surface,
    Color? text,
    Color? primary,
    Color? disabled,
  }) {
    return AppThemeExtension(
      cardBackground: cardBackground ?? this.cardBackground,
      cardBorder: cardBorder ?? this.cardBorder,
      subtleText: subtleText ?? this.subtleText,
      inputBackground: inputBackground ?? this.inputBackground,
      inputBorder: inputBorder ?? this.inputBorder,
      badgeBackground: badgeBackground ?? this.badgeBackground,
      badgeText: badgeText ?? this.badgeText,
      surface: surface ?? this.surface,
      text: text ?? this.text,
      primary: primary ?? this.primary,
      disabled: disabled ?? this.disabled,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t) ?? cardBackground,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t) ?? cardBorder,
      subtleText: Color.lerp(subtleText, other.subtleText, t) ?? subtleText,
      inputBackground: Color.lerp(inputBackground, other.inputBackground, t) ?? inputBackground,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t) ?? inputBorder,
      badgeBackground: Color.lerp(badgeBackground, other.badgeBackground, t) ?? badgeBackground,
      badgeText: Color.lerp(badgeText, other.badgeText, t) ?? badgeText,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      text: Color.lerp(text, other.text, t) ?? text,
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      disabled: Color.lerp(disabled, other.disabled, t) ?? disabled,
    );
  }

  /// Retrieves the [AppThemeExtension] from the ambient [ThemeData] or defaults to [AppThemeExtension.light].
  static AppThemeExtension of(BuildContext context) {
    return Theme.of(context).extension<AppThemeExtension>() ??
        AppThemeExtension.light();
  }
}

extension AppThemeContext on BuildContext {
  AppThemeExtension get appTheme => AppThemeExtension.of(this);
}



