import 'package:flutter/material.dart';
import '../../theme/app_theme_extension.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

/// A themed divider line widget supporting horizontal and vertical axes,
/// optional middle label text, and accessibility semantics.
class AppDivider extends StatelessWidget {
  /// Creates a divider with horizontal axis by default.
  const AppDivider({
    super.key,
    this.axis = Axis.horizontal,
    this.thickness = 1.0,
    this.indent,
    this.endIndent,
    this.color,
    this.label,
    this.labelStyle,
    this.spacing = 0.0,
  });

  /// Creates a vertical divider.
  const AppDivider.vertical({
    super.key,
    this.thickness = 1.0,
    this.indent,
    this.endIndent,
    this.color,
    this.label,
    this.labelStyle,
    this.spacing = 0.0,
  }) : axis = Axis.vertical;

  /// Creates a divider with a centered label.
  const AppDivider.withLabel(
    this.label, {
    super.key,
    this.axis = Axis.horizontal,
    this.thickness = 1.0,
    this.indent,
    this.endIndent,
    this.color,
    this.labelStyle,
    this.spacing = 0.0,
  });

  /// Direction of the divider line.
  final Axis axis;

  /// Thickness of the divider line in logical pixels.
  final double thickness;

  /// The amount of empty space to the leading edge of the divider.
  final double? indent;

  /// The amount of empty space to the trailing edge of the divider.
  final double? endIndent;

  /// The color of the divider line. Defaults to [AppThemeExtension.cardBorder].
  final Color? color;

  /// Optional text label displayed in the center of the divider.
  final String? label;

  /// Custom text style for the center label.
  final TextStyle? labelStyle;

  /// Padding space surrounding the divider perpendicular to its axis.
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? context.appTheme.cardBorder;
    final effectiveLabelStyle = labelStyle ??
        AppTypography.bodySmall.copyWith(
          color: context.appTheme.subtleText,
        );

    if (axis == Axis.horizontal) {
      if (label == null || label!.isEmpty) {
        return Semantics(
          container: true,
          label: 'Divider',
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: spacing),
            child: Divider(
              height: thickness,
              thickness: thickness,
              indent: indent,
              endIndent: endIndent,
              color: effectiveColor,
            ),
          ),
        );
      }

      return Semantics(
        container: true,
        label: label,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: spacing),
          child: Row(
            children: [
              Expanded(
                child: Divider(
                  height: thickness,
                  thickness: thickness,
                  indent: indent,
                  endIndent: AppSpacing.sm,
                  color: effectiveColor,
                ),
              ),
              Flexible(
                child: Text(
                  label!,
                  style: effectiveLabelStyle,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                child: Divider(
                  height: thickness,
                  thickness: thickness,
                  indent: AppSpacing.sm,
                  endIndent: endIndent,
                  color: effectiveColor,
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      if (label == null || label!.isEmpty) {
        return Semantics(
          container: true,
          label: 'Divider',
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing),
            child: VerticalDivider(
              width: thickness,
              thickness: thickness,
              indent: indent,
              endIndent: endIndent,
              color: effectiveColor,
            ),
          ),
        );
      }

      return Semantics(
        container: true,
        label: label,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing),
          child: Column(
            children: [
              Expanded(
                child: VerticalDivider(
                  width: thickness,
                  thickness: thickness,
                  indent: indent,
                  endIndent: AppSpacing.sm,
                  color: effectiveColor,
                ),
              ),
              RotatedBox(
                quarterTurns: 3,
                child: Text(
                  label!,
                  style: effectiveLabelStyle,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                child: VerticalDivider(
                  width: thickness,
                  thickness: thickness,
                  indent: AppSpacing.sm,
                  endIndent: endIndent,
                  color: effectiveColor,
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
}
