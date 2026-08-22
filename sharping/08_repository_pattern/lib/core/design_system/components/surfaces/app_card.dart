import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.elevation = 0.0,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.header,
    this.footer,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double elevation;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final radius = borderRadius ?? AppRadius.radiusLg;
    final bg = backgroundColor ?? appTheme.cardBackground;
    final border = borderColor ?? appTheme.cardBorder;

    final Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (header != null) ...[
          Padding(
            padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
            child: header,
          ),
          Divider(height: 1, color: border),
        ],
        Padding(
          padding: header != null || footer != null
              ? (padding ?? const EdgeInsets.all(AppSpacing.lg))
              : (padding ?? const EdgeInsets.all(AppSpacing.lg)),
          child: child,
        ),
        if (footer != null) ...[
          Divider(height: 1, color: border),
          Padding(
            padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
            child: footer,
          ),
        ],
      ],
    );

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: Border.all(color: border),
        boxShadow: elevation > 0
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: elevation * 0.05),
                  blurRadius: elevation * 4,
                  offset: Offset(0, elevation * 2),
                ),
              ]
            : null,
      ),
      child: onTap != null
          ? Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: content,
              ),
            )
          : content,
    );
  }
}
