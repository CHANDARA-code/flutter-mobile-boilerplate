import 'package:flutter/material.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_shadows.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/tokens/app_typography.dart';

/// Reusable presentation container card for showcasing design system components.
class ComponentPreviewCard extends StatelessWidget {

  const ComponentPreviewCard({
    super.key,
    required this.title,
    required this.description,
    required this.child,
    this.badgeText,
    this.badgeColor,
    this.actions,
  });
  final String title;
  final String description;
  final Widget child;
  final String? badgeText;
  final Color? badgeColor;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.cardBackground,
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: theme.cardBorder),
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header section
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: theme.surface.withValues(alpha: 0.5),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.md),
              ),
              border: Border(
                bottom: BorderSide(color: theme.cardBorder),
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 460;
                final titleBlock = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: AppTypography.titleMedium.copyWith(
                              color: theme.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (badgeText != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: (badgeColor ?? theme.primary).withValues(alpha: 0.15),
                              borderRadius: AppRadius.radiusFull,
                              border: Border.all(
                                color: (badgeColor ?? theme.primary).withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              badgeText!,
                              style: AppTypography.bodySmall.copyWith(
                                color: badgeColor ?? theme.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      description,
                      style: AppTypography.bodySmall.copyWith(
                        color: theme.subtleText,
                      ),
                    ),
                  ],
                );

                if (isNarrow && actions != null) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      titleBlock,
                      const SizedBox(height: AppSpacing.sm),
                      actions!,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: titleBlock),
                    if (actions != null) ...[
                      const SizedBox(width: AppSpacing.md),
                      actions!,
                    ],
                  ],
                );
              },
            ),
          ),
          // Interactive Preview Area
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: child,
          ),
        ],
      ),
    );
  }
}
