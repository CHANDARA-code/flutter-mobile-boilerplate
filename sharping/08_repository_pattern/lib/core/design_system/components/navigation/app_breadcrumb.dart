import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppBreadcrumbItem {
  const AppBreadcrumbItem({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;
}

class AppBreadcrumb extends StatelessWidget {
  const AppBreadcrumb({
    super.key,
    required this.items,
    this.separator,
  });

  final List<AppBreadcrumbItem> items;
  final Widget? separator;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final effectiveSeparator = separator ??
        Icon(Icons.chevron_right, size: 16, color: appTheme.subtleText);

    final children = <Widget>[];
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final isLast = i == items.length - 1;

      children.add(
        Semantics(
          link: item.onTap != null,
          label: item.label,
          child: GestureDetector(
            onTap: item.onTap,
            child: Text(
              item.label,
              style: AppTypography.bodySmall.copyWith(
                color: isLast ? appTheme.text : appTheme.primary,
                fontWeight: isLast ? FontWeight.w600 : FontWeight.w400,
                decoration:
                    item.onTap != null ? TextDecoration.underline : null,
                decorationColor: appTheme.primary,
              ),
            ),
          ),
        ),
      );

      if (!isLast) {
        children.add(Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: effectiveSeparator,
        ),);
      }
    }

    return Semantics(
      label: 'Navigation breadcrumb',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}
