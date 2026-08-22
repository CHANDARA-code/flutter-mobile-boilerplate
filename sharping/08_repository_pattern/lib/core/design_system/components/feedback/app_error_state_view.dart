import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppErrorStateView extends StatelessWidget {
  const AppErrorStateView({
    super.key,
    this.title = 'Something went wrong',
    this.description,
    this.onRetry,
    this.icon = Icons.error_outline,
    this.error,
  });

  final String title;
  final String? description;
  final VoidCallback? onRetry;
  final IconData icon;
  final Object? error;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return Semantics(
      label: title,
      liveRegion: true,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 64, color: AppColors.error),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                style: AppTypography.titleMedium.copyWith(
                  color: appTheme.text,
                  fontWeight: FontWeight.w600,
                ),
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
              if (error != null && _isDebugMode) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.errorBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '$error',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
              if (onRetry != null) ...[
                const SizedBox(height: AppSpacing.xl),
                ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: appTheme.primary,
                    foregroundColor: AppColors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  bool get _isDebugMode {
    bool debug = false;
    assert(() {
      debug = true;
      return true;
    }());
    return debug;
  }
}
