import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';

enum AppButtonVariant { primary, secondary, outline, ghost, danger }
enum AppButtonSize { sm, md, lg }

/// Atomic Reusable Button Component
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final Widget? icon;
  final bool isLoading;
  final bool isFullWidth;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Dimensions based on size
    final double height;
    final EdgeInsets padding;
    final double fontSize;

    switch (size) {
      case AppButtonSize.sm:
        height = 36.0;
        padding = const EdgeInsets.symmetric(horizontal: AppSpacing.md);
        fontSize = 13.0;
        break;
      case AppButtonSize.md:
        height = 44.0;
        padding = const EdgeInsets.symmetric(horizontal: AppSpacing.lg);
        fontSize = 14.0;
        break;
      case AppButtonSize.lg:
        height = 52.0;
        padding = const EdgeInsets.symmetric(horizontal: AppSpacing.xl);
        fontSize = 16.0;
        break;
    }

    // Colors based on variant
    Color backgroundColor;
    Color foregroundColor;
    BorderSide borderSide = BorderSide.none;

    switch (variant) {
      case AppButtonVariant.primary:
        backgroundColor = AppColors.primary600;
        foregroundColor = AppColors.white;
        break;
      case AppButtonVariant.secondary:
        backgroundColor = isDark ? AppColors.gray800 : AppColors.primary50;
        foregroundColor = isDark ? AppColors.primary200 : AppColors.primary700;
        break;
      case AppButtonVariant.outline:
        backgroundColor = Colors.transparent;
        foregroundColor = isDark ? AppColors.gray200 : AppColors.gray800;
        borderSide = BorderSide(color: isDark ? AppColors.gray700 : AppColors.gray300);
        break;
      case AppButtonVariant.ghost:
        backgroundColor = Colors.transparent;
        foregroundColor = isDark ? AppColors.gray300 : AppColors.gray700;
        break;
      case AppButtonVariant.danger:
        backgroundColor = AppColors.error;
        foregroundColor = AppColors.white;
        break;
    }

    Widget content = Row(
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ] else if (icon != null) ...[
          icon!,
          const SizedBox(width: AppSpacing.sm),
        ],
        Text(
          label,
          style: TextStyle(
            color: foregroundColor,
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

    return SizedBox(
      height: height,
      width: isFullWidth ? double.infinity : null,
      child: Material(
        color: onPressed == null || isLoading ? backgroundColor.withOpacity(0.5) : backgroundColor,
        borderRadius: AppRadius.radiusMd,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.radiusMd,
          side: borderSide,
        ),
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: AppRadius.radiusMd,
          child: Padding(
            padding: padding,
            child: content,
          ),
        ),
      ),
    );
  }
}
