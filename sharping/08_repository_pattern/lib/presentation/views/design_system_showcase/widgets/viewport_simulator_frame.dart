import 'package:flutter/material.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_shadows.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../models/viewport_mode.dart';

/// Canvas container that renders components directly (responsive mode) or wraps them in
/// a simulated physical device bezel frame with overridden MediaQuery dimensions.
class ViewportSimulatorFrame extends StatelessWidget {

  const ViewportSimulatorFrame({
    super.key,
    required this.mode,
    required this.child,
    this.onResetToResponsive,
  });
  final ViewportMode mode;
  final Widget child;
  final VoidCallback? onResetToResponsive;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    if (!mode.isConstrained) {
      return child;
    }

    final targetWidth = mode.width!;
    final targetHeight = mode.height!;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Device Top Frame Bar
            Container(
              width: targetWidth,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: theme.inputBackground,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.lg),
                ),
                border: Border.all(color: theme.cardBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(mode.icon, size: 16, color: theme.primary),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            'Simulated Viewport: ${mode.label}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySmall.copyWith(
                              color: theme.text,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onResetToResponsive != null)
                    InkWell(
                      onTap: onResetToResponsive,
                      borderRadius: AppRadius.radiusSm,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 2,
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.close_fullscreen_rounded, size: 14, color: theme.subtleText),
                            const SizedBox(width: 4),
                            Text(
                              'Exit Simulator',
                              style: AppTypography.bodySmall.copyWith(
                                color: theme.subtleText,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Simulated Device Screen Canvas Frame
            Container(
              key: const Key('viewport_simulator_canvas'),
              width: targetWidth,
              height: targetHeight,
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppRadius.lg),
                ),
                border: Border(
                  left: BorderSide(color: theme.cardBorder),
                  right: BorderSide(color: theme.cardBorder),
                  bottom: BorderSide(color: theme.cardBorder),
                ),
                boxShadow: AppShadows.lg,
              ),
              clipBehavior: Clip.antiAlias,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  size: Size(targetWidth, targetHeight),
                ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
