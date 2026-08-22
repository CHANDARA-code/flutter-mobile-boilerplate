import 'package:flutter/material.dart';
import '../theme/app_theme_extension.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_shadows.dart';
import '../tokens/app_spacing.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.paddingLg,
    this.onTap,
    this.hasShadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool hasShadow;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    final Widget cardContent = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: theme.cardBackground,
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: theme.cardBorder),
        boxShadow: hasShadow ? AppShadows.sm : null,
      ),
      child: child,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.radiusMd,
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }
}
