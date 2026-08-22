import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppTooltip extends StatelessWidget {
  const AppTooltip({
    super.key,
    required this.message,
    required this.child,
    this.preferBelow = true,
    this.showDuration = const Duration(seconds: 2),
    this.waitDuration = const Duration(milliseconds: 500),
    this.triggerMode = TooltipTriggerMode.longPress,
  });

  final String message;
  final Widget child;
  final bool preferBelow;
  final Duration showDuration;
  final Duration waitDuration;
  final TooltipTriggerMode triggerMode;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return Tooltip(
      message: message,
      preferBelow: preferBelow,
      showDuration: showDuration,
      waitDuration: waitDuration,
      triggerMode: triggerMode,
      decoration: BoxDecoration(
        color: appTheme.text,
        borderRadius: AppRadius.radiusSm,
      ),
      textStyle: AppTypography.bodySmall.copyWith(
        color: appTheme.surface,
        fontSize: 11,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: child,
    );
  }
}
