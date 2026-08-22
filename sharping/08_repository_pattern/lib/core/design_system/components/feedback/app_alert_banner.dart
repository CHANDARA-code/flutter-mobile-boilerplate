import 'package:flutter/material.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

enum AppAlertType { success, error, warning, info }

class AppAlertBanner extends StatelessWidget {
  const AppAlertBanner({
    super.key,
    required this.type,
    required this.title,
    this.description,
    this.onDismiss,
    this.action,
    this.icon,
  });

  final AppAlertType type;
  final String title;
  final String? description;
  final VoidCallback? onDismiss;
  final Widget? action;
  final Widget? icon;

  Color get _bgColor {
    switch (type) {
      case AppAlertType.success:
        return AppColors.successBg;
      case AppAlertType.error:
        return AppColors.errorBg;
      case AppAlertType.warning:
        return AppColors.warningBg;
      case AppAlertType.info:
        return AppColors.infoBg;
    }
  }

  Color get _accentColor {
    switch (type) {
      case AppAlertType.success:
        return AppColors.success;
      case AppAlertType.error:
        return AppColors.error;
      case AppAlertType.warning:
        return AppColors.warning;
      case AppAlertType.info:
        return AppColors.info;
    }
  }

  IconData get _defaultIcon {
    switch (type) {
      case AppAlertType.success:
        return Icons.check_circle_outline;
      case AppAlertType.error:
        return Icons.error_outline;
      case AppAlertType.warning:
        return Icons.warning_amber_outlined;
      case AppAlertType.info:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor;

    return Semantics(
      label: title,
      liveRegion: true,
      child: Container(
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: AppRadius.radiusMd,
          border: Border(
            left: BorderSide(color: accent, width: 4),
          ),
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            icon ??
                Icon(_defaultIcon, color: accent, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.gray800,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      description!,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.gray600,
                      ),
                    ),
                  ],
                  if (action != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    action!,
                  ],
                ],
              ),
            ),
            if (onDismiss != null)
              GestureDetector(
                onTap: () {
                  AppHaptics.light();
                  onDismiss!();
                },
                child: Semantics(
                  button: true,
                  label: 'Dismiss',
                  child: const Icon(Icons.close, size: 16, color: AppColors.gray500),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
