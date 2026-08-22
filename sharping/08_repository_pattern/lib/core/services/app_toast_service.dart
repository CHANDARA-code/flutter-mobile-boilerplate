import 'package:flutter/material.dart';
import 'package:repository_pattern/core/design_system/components/feedback/app_toast_snackbar.dart';

/// Global overlay-based toast/snackbar service that does NOT require a
/// [BuildContext] at call sites. Use [AppToastService.init] once at the
/// root [MaterialApp] to register the [GlobalKey<ScaffoldMessengerState>],
/// then call [AppToastService.show*] from anywhere — ViewModels, Repositories,
/// network interceptors, etc.
///
/// ### Setup (in app.dart / MaterialApp)
/// ```dart
/// MaterialApp(
///   scaffoldMessengerKey: AppToastService.messengerKey,
///   ...
/// )
/// ```
///
/// ### Usage from anywhere
/// ```dart
/// AppToastService.showSuccess('Post saved offline');
/// AppToastService.showError('Network request failed');
/// AppToastService.show('Cache cleared', type: AppToastType.info);
/// ```
class AppToastService {
  AppToastService._();

  /// Register this key on [MaterialApp.scaffoldMessengerKey].
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// Show a toast without a BuildContext.
  static void show(
    String message, {
    AppToastType type = AppToastType.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final state = messengerKey.currentState;
    if (state == null) return;

    state.hideCurrentSnackBar();
    state.showSnackBar(
      _buildSnackBar(
        message,
        type: type,
        duration: duration,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    );
  }

  /// Convenience: success toast.
  static void showSuccess(String message, {Duration? duration}) =>
      show(message, type: AppToastType.success, duration: duration ?? const Duration(seconds: 3));

  /// Convenience: error toast.
  static void showError(String message, {Duration? duration}) =>
      show(message, type: AppToastType.error, duration: duration ?? const Duration(seconds: 4));

  /// Convenience: warning toast.
  static void showWarning(String message, {Duration? duration}) =>
      show(message, type: AppToastType.warning, duration: duration ?? const Duration(seconds: 3));

  /// Convenience: info toast.
  static void showInfo(String message, {Duration? duration}) =>
      show(message, type: AppToastType.info, duration: duration ?? const Duration(seconds: 3));

  static SnackBar _buildSnackBar(
    String message, {
    required AppToastType type,
    required Duration duration,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final bg = _bgForType(type);
    final fg = _fgForType(type);
    return SnackBar(
      duration: duration,
      behavior: SnackBarBehavior.floating,
      backgroundColor: bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      content: AppToastContent(message: message, type: type),
      action: actionLabel != null
          ? SnackBarAction(
              label: actionLabel,
              textColor: fg,
              onPressed: onAction ?? () {},
            )
          : null,
    );
  }

  static Color _bgForType(AppToastType type) {
    switch (type) {
      case AppToastType.success:
        return const Color(0xFFECFDF5);
      case AppToastType.error:
        return const Color(0xFFFEF2F2);
      case AppToastType.warning:
        return const Color(0xFFFFFBEB);
      case AppToastType.info:
        return const Color(0xFFEFF6FF);
    }
  }

  static Color _fgForType(AppToastType type) {
    switch (type) {
      case AppToastType.success:
        return const Color(0xFF059669);
      case AppToastType.error:
        return const Color(0xFFDC2626);
      case AppToastType.warning:
        return const Color(0xFFD97706);
      case AppToastType.info:
        return const Color(0xFF2563EB);
    }
  }
}
