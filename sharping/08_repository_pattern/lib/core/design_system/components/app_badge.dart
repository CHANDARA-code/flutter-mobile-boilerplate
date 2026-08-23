import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';

enum AppBadgeVariant { neutral, success, warning, error, info, ram, disk, cloud }

class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.variant = AppBadgeVariant.neutral,
    this.icon,
  });

  final String label;
  final AppBadgeVariant variant;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;

    switch (variant) {
      case AppBadgeVariant.neutral:
        bg = AppColors.gray100;
        fg = AppColors.gray700;
        break;
      case AppBadgeVariant.success:
        bg = AppColors.successBg;
        fg = AppColors.success;
        break;
      case AppBadgeVariant.warning:
        bg = AppColors.warningBg;
        fg = AppColors.warning;
        break;
      case AppBadgeVariant.error:
        bg = AppColors.errorBg;
        fg = AppColors.error;
        break;
      case AppBadgeVariant.info:
        bg = AppColors.infoBg;
        fg = AppColors.info;
        break;
      case AppBadgeVariant.ram:
        bg = AppColors.warningBg;
        fg = AppColors.ramCacheColor;
        break;
      case AppBadgeVariant.disk:
        bg = const Color(0xFFF3E8FF);
        fg = AppColors.diskDbColor;
        break;
      case AppBadgeVariant.cloud:
        bg = AppColors.primary50;
        fg = AppColors.cloudApiColor;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.radiusFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            icon!,
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
