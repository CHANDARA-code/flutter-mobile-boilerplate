import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../core/design_system/tokens/app_haptics.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_shadows.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/services/app_toast_service.dart';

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
    this.codeSnippet,
  });

  final String title;
  final String description;
  final Widget child;
  final String? badgeText;
  final Color? badgeColor;
  final Widget? actions;
  final String? codeSnippet;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    final copyButton = (codeSnippet != null && codeSnippet!.isNotEmpty)
        ? IconButton(
            key: Key('btn_copy_${title.toLowerCase().replaceAll(RegExp('[^a-z0-9_]'), '_')}'),
            icon: Icon(
              Icons.copy_rounded,
              size: 18,
              color: theme.primary,
            ),
            tooltip: 'Copy Dart Code',
            splashRadius: 18,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: () async {
              await AppHaptics.light();
              await Clipboard.setData(ClipboardData(text: codeSnippet!));
              AppToastService.showSuccess('Copied to clipboard!');
            },
          )
        : null;

    final trailingActions = (actions != null || copyButton != null)
        ? Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (actions != null) actions!,
              if (copyButton != null) copyButton,
            ],
          )
        : null;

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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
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
                              color: (badgeColor ?? theme.primary)
                                  .withValues(alpha: 0.15),
                              borderRadius: AppRadius.radiusFull,
                              border: Border.all(
                                color: (badgeColor ?? theme.primary)
                                    .withValues(alpha: 0.3),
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

                if (isNarrow && trailingActions != null) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      titleBlock,
                      const SizedBox(height: AppSpacing.sm),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: trailingActions,
                      ),
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: titleBlock),
                    if (trailingActions != null) ...[
                      const SizedBox(width: AppSpacing.md),
                      trailingActions,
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
