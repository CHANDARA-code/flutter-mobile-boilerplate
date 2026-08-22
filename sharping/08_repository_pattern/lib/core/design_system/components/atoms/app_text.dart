import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_typography.dart';

enum AppTextVariant {
  displayLarge,
  titleLarge,
  titleMedium,
  bodyLarge,
  bodyMedium,
  bodySmall,
  labelSmall,
}

class AppText extends StatelessWidget {
  const AppText(
    this.text, {
    super.key,
    this.variant = AppTextVariant.bodyMedium,
    this.color,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.fontWeight,
    this.semanticsLabel,
  });

  final String text;
  final AppTextVariant variant;
  final Color? color;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final FontWeight? fontWeight;
  final String? semanticsLabel;

  TextStyle _baseStyle(AppTextVariant v) {
    switch (v) {
      case AppTextVariant.displayLarge:
        return AppTypography.displayLarge;
      case AppTextVariant.titleLarge:
        return AppTypography.titleLarge;
      case AppTextVariant.titleMedium:
        return AppTypography.titleMedium;
      case AppTextVariant.bodyLarge:
        return AppTypography.bodyLarge;
      case AppTextVariant.bodyMedium:
        return AppTypography.bodyMedium;
      case AppTextVariant.bodySmall:
        return AppTypography.bodySmall;
      case AppTextVariant.labelSmall:
        return AppTypography.bodySmall.copyWith(
          fontSize: 10.0,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final effectiveColor = color ?? appTheme.text;

    final style = _baseStyle(variant).copyWith(
      color: effectiveColor,
      fontWeight: fontWeight,
    );

    final textWidget = Text(
      text,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      semanticsLabel: semanticsLabel,
    );

    return textWidget;
  }
}
