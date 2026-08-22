import 'package:flutter/material.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

enum AppToastType { success, error, warning, info }

class AppToastSnackbar {
  AppToastSnackbar._();

  static void show(
    BuildContext context, {
    required String message,
    AppToastType type = AppToastType.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final colors = _colorsForType(type);
    final icon = _iconForType(type);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: duration,
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.bg,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
        content: AppToastContent(message: message, type: type),
        action: actionLabel != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: colors.fg,
                onPressed: onAction ?? () {},
              )
            : null,
      ),
    );
  }

  static _ToastColors _colorsForType(AppToastType type) {
    switch (type) {
      case AppToastType.success:
        return const _ToastColors(bg: AppColors.successBg, fg: AppColors.success);
      case AppToastType.error:
        return const _ToastColors(bg: AppColors.errorBg, fg: AppColors.error);
      case AppToastType.warning:
        return const _ToastColors(bg: AppColors.warningBg, fg: AppColors.warning);
      case AppToastType.info:
        return const _ToastColors(bg: AppColors.infoBg, fg: AppColors.info);
    }
  }

  static IconData _iconForType(AppToastType type) {
    switch (type) {
      case AppToastType.success:
        return Icons.check_circle_outline;
      case AppToastType.error:
        return Icons.error_outline;
      case AppToastType.warning:
        return Icons.warning_amber_outlined;
      case AppToastType.info:
        return Icons.info_outline;
    }
  }
}

class _ToastColors {
  const _ToastColors({required this.bg, required this.fg});
  final Color bg;
  final Color fg;
}

/// Testable widget version of toast inner content.
class AppToastContent extends StatelessWidget {
  const AppToastContent({
    super.key,
    required this.message,
    required this.type,
  });

  final String message;
  final AppToastType type;

  Color get _iconColor {
    switch (type) {
      case AppToastType.success:
        return AppColors.success;
      case AppToastType.error:
        return AppColors.error;
      case AppToastType.warning:
        return AppColors.warning;
      case AppToastType.info:
        return AppColors.info;
    }
  }

  IconData get _icon {
    switch (type) {
      case AppToastType.success:
        return Icons.check_circle_outline;
      case AppToastType.error:
        return Icons.error_outline;
      case AppToastType.warning:
        return Icons.warning_amber_outlined;
      case AppToastType.info:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(_icon, color: _iconColor, size: 20),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            message,
            style: AppTypography.bodyMedium.copyWith(color: AppColors.gray800),
          ),
        ),
      ],
    );
  }
}
