import 'package:flutter/material.dart';
import '../../core/design_system/components/feedback/app_toast_snackbar.dart';
import '../../core/design_system/tokens/app_colors.dart';
import '../../core/design_system/tokens/app_radius.dart';

/// Global, context-free toast & snackbar feedback service.
class AppToastService {
  AppToastService._();

  /// Global key connected to the root [MaterialApp.scaffoldMessengerKey].
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// Shows a floating success toast banner.
  static void showSuccess(
    String message, {
    Duration duration = const Duration(seconds: 2),
  }) {
    _showToast(message, AppToastType.success, duration);
  }

  /// Shows a floating error toast banner.
  static void showError(
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    _showToast(message, AppToastType.error, duration);
  }

  /// Shows a floating warning toast banner.
  static void showWarning(
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    _showToast(message, AppToastType.warning, duration);
  }

  /// Shows a floating info toast banner.
  static void showInfo(
    String message, {
    Duration duration = const Duration(seconds: 2),
  }) {
    _showToast(message, AppToastType.info, duration);
  }

  /// Dismisses any currently visible toast/snackBar.
  static void dismiss() {
    messengerKey.currentState?.removeCurrentSnackBar();
  }

  static void _showToast(
    String message,
    AppToastType type,
    Duration duration,
  ) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;

    final colors = _colorsForType(type);

    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: duration,
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.bg,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
        content: AppToastContent(message: message, type: type),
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
}

class _ToastColors {
  const _ToastColors({required this.bg, required this.fg});
  final Color bg;
  final Color fg;
}
