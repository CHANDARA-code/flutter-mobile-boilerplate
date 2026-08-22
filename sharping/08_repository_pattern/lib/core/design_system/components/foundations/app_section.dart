import 'package:flutter/material.dart';
import '../../responsive/responsive_layout.dart';
import '../../theme/app_theme_extension.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';
import 'app_divider.dart';

/// A structured content grouping section with optional header (title, subtitle, trailing action),
/// responsive padding, divider, and card container styling.
class AppSection extends StatelessWidget {
  /// Standard section layout.
  const AppSection({
    super.key,
    this.title,
    this.subtitle,
    this.titleWidget,
    this.subtitleWidget,
    this.trailing,
    required this.child,
    this.padding,
    this.showDivider = false,
    this.backgroundColor,
    this.borderRadius,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  /// Card-styled section layout with default rounded borders and divider.
  const AppSection.card({
    super.key,
    this.title,
    this.subtitle,
    this.titleWidget,
    this.subtitleWidget,
    this.trailing,
    required this.child,
    this.padding,
    this.showDivider = true,
    this.backgroundColor,
    this.borderRadius = AppRadius.radiusMd,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  /// The text title for the section header.
  final String? title;

  /// The text subtitle for the section header.
  final String? subtitle;

  /// Custom title widget overriding [title].
  final Widget? titleWidget;

  /// Custom subtitle widget overriding [subtitle].
  final Widget? subtitleWidget;

  /// Action or badge widget placed at the trailing edge of the section header.
  final Widget? trailing;

  /// The main content widget of the section.
  final Widget child;

  /// Explicit padding around the section content. Defaults to responsive padding.
  final EdgeInsetsGeometry? padding;

  /// Whether to display an [AppDivider] below the section content. Defaults to false.
  final bool showDivider;

  /// Background color for the section container.
  final Color? backgroundColor;

  /// Border radius for the section container.
  final BorderRadius? borderRadius;

  /// Alignment of children along the cross axis. Defaults to [CrossAxisAlignment.start].
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final hasTitle = title != null || titleWidget != null;
    final hasSubtitle = subtitle != null || subtitleWidget != null;
    final hasHeader = hasTitle || hasSubtitle || trailing != null;

    Widget? headerWidget;
    if (hasHeader) {
      final titleColumn = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasTitle)
            titleWidget ??
                Semantics(
                  header: true,
                  child: Text(
                    title!,
                    style: AppTypography.titleMedium.copyWith(
                      color: context.appTheme.text,
                    ),
                  ),
                ),
          if (hasSubtitle) ...[
            const SizedBox(height: AppSpacing.xxs),
            subtitleWidget ??
                Text(
                  subtitle!,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appTheme.subtleText,
                  ),
                ),
          ],
        ],
      );

      headerWidget = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: titleColumn),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.sm),
            trailing!,
          ],
        ],
      );
    }

    final isMobile = MediaQuery.sizeOf(context).width < AppBreakpoints.mobileMax;
    final effectivePadding = padding ?? (isMobile ? AppSpacing.paddingMd : AppSpacing.paddingLg);
    final effectiveBg = backgroundColor ?? (borderRadius != null ? context.appTheme.cardBackground : null);

    Widget content = Padding(
      padding: effectivePadding,
      child: Column(
        crossAxisAlignment: crossAxisAlignment,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (headerWidget != null) ...[
            headerWidget,
            const SizedBox(height: AppSpacing.md),
          ],
          child,
          if (showDivider) ...[
            const SizedBox(height: AppSpacing.md),
            const AppDivider(),
          ],
        ],
      ),
    );

    if (effectiveBg != null || borderRadius != null) {
      content = DecoratedBox(
        decoration: BoxDecoration(
          color: effectiveBg,
          borderRadius: borderRadius,
          border: borderRadius != null
              ? Border.all(color: context.appTheme.cardBorder)
              : null,
        ),
        child: content,
      );
    }

    return content;
  }
}
