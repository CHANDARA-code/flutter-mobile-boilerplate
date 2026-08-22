import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

enum AppStatTrend { up, down, neutral }

class AppStatTile extends StatelessWidget {
  const AppStatTile({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.trend,
    this.trendLabel,
    this.icon,
    this.iconColor,
    this.accentColor,
    this.onTap,
  });

  final String label;
  final String value;
  final String? subtitle;
  final AppStatTrend? trend;
  final String? trendLabel;
  final IconData? icon;
  final Color? iconColor;
  final Color? accentColor;
  final VoidCallback? onTap;

  Color _trendColor(AppStatTrend? t) {
    switch (t) {
      case AppStatTrend.up:
        return AppColors.success;
      case AppStatTrend.down:
        return AppColors.error;
      case AppStatTrend.neutral:
      case null:
        return AppColors.gray500;
    }
  }

  IconData _trendIcon(AppStatTrend? t) {
    switch (t) {
      case AppStatTrend.up:
        return Icons.trending_up;
      case AppStatTrend.down:
        return Icons.trending_down;
      case AppStatTrend.neutral:
      case null:
        return Icons.trending_flat;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final accent = accentColor ?? appTheme.primary;
    final iconFg = iconColor ?? accent;

    Widget tile = Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: appTheme.cardBackground,
        borderRadius: AppRadius.radiusLg,
        border: Border.all(color: appTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: appTheme.subtleText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.1),
                    borderRadius: AppRadius.radiusSm,
                  ),
                  child: Icon(icon, size: 18, color: iconFg),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: AppTypography.displayLarge.copyWith(
              color: appTheme.text,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subtitle != null || trend != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                if (trend != null) ...[
                  Icon(
                    _trendIcon(trend),
                    size: 14,
                    color: _trendColor(trend),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                ],
                if (trendLabel != null)
                  Text(
                    trendLabel!,
                    style: AppTypography.bodySmall.copyWith(
                      color: _trendColor(trend),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (subtitle != null) ...[
                  if (trendLabel != null) const SizedBox(width: AppSpacing.xxs),
                  Flexible(
                    child: Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: appTheme.subtleText,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );

    if (onTap != null) {
      tile = GestureDetector(onTap: onTap, child: tile);
    }

    return tile;
  }
}
