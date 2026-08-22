import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppEmptyStateView extends StatelessWidget {
  const AppEmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.action,
    this.iconSize = 64.0,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String? description;
  final Widget? action;
  final double iconSize;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final effectiveIconColor = iconColor ?? appTheme.disabled;

    return Semantics(
      label: title,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: iconSize, color: effectiveIconColor),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                style: AppTypography.titleMedium.copyWith(color: appTheme.text),
                textAlign: TextAlign.center,
              ),
              if (description != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  description!,
                  style: AppTypography.bodyMedium.copyWith(
                    color: appTheme.subtleText,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: AppSpacing.xl),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
