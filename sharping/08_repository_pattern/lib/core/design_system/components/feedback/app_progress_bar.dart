import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    this.value,
    this.label,
    this.showPercentage = false,
    this.height = 8.0,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius,
  });

  final double? value;
  final String? label;
  final bool showPercentage;
  final double height;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final bg = backgroundColor ?? appTheme.cardBorder;
    final fg = foregroundColor ?? appTheme.primary;
    final radius = borderRadius ?? AppRadius.radiusFull;
    final pct = value != null ? (value! * 100).round() : null;
    final semanticLabel = label ??
        (pct != null ? 'Progress $pct%' : 'Loading');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null || showPercentage)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (label != null)
                Flexible(
                  child: Text(
                    label!,
                    style: AppTypography.bodySmall.copyWith(
                      color: appTheme.text,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              if (showPercentage && pct != null)
                Text(
                  '$pct%',
                  style: AppTypography.bodySmall.copyWith(
                    color: appTheme.subtleText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        if (label != null || showPercentage) const SizedBox(height: AppSpacing.xs),
        Semantics(
          label: semanticLabel,
          value: pct != null ? '$pct%' : null,
          child: ClipRRect(
            borderRadius: radius,
            child: SizedBox(
              height: height,
              child: LinearProgressIndicator(
                value: value,
                backgroundColor: bg,
                valueColor: AlwaysStoppedAnimation<Color>(fg),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
