import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppPagination extends StatelessWidget {
  const AppPagination({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
    this.siblingCount = 1,
    this.showFirstLast = true,
  });

  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;
  final int siblingCount;
  final bool showFirstLast;

  List<Object> _buildPageItems() {
    final items = <Object>[];
    final left = (currentPage - siblingCount).clamp(1, totalPages);
    final right = (currentPage + siblingCount).clamp(1, totalPages);

    if (showFirstLast && left > 1) {
      items.add(1);
      if (left > 2) items.add('...');
    }

    for (int i = left; i <= right; i++) {
      items.add(i);
    }

    if (showFirstLast && right < totalPages) {
      if (right < totalPages - 1) items.add('...');
      items.add(totalPages);
    }

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final pages = _buildPageItems();

    Widget pageButton(int page) {
      final isSelected = page == currentPage;
      return Semantics(
        selected: isSelected,
        label: 'Page $page',
        button: true,
        child: GestureDetector(
          onTap: isSelected
              ? null
              : () {
                  AppHaptics.selection();
                  onPageChanged(page);
                },
          child: Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
            decoration: BoxDecoration(
              color: isSelected ? appTheme.primary : Colors.transparent,
              borderRadius: AppRadius.radiusMd,
              border: isSelected
                  ? null
                  : Border.all(color: appTheme.inputBorder),
            ),
            child: Center(
              child: Text(
                '$page',
                style: AppTypography.bodySmall.copyWith(
                  color: isSelected ? AppColors.white : appTheme.text,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget navButton(IconData icon, int page, bool disabled) {
      return Semantics(
        button: true,
        enabled: !disabled,
        child: GestureDetector(
          onTap: disabled
              ? null
              : () {
                  AppHaptics.selection();
                  onPageChanged(page);
                },
          child: Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
            decoration: BoxDecoration(
              borderRadius: AppRadius.radiusMd,
              border: Border.all(
                color: disabled ? appTheme.disabled : appTheme.inputBorder,
              ),
            ),
            child: Icon(
              icon,
              size: 16,
              color: disabled ? appTheme.disabled : appTheme.text,
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showFirstLast)
            navButton(Icons.first_page, 1, currentPage == 1),
          navButton(Icons.chevron_left, currentPage - 1, currentPage == 1),
          ...pages.map((p) {
            if (p is int) return pageButton(p);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Text('...', style: AppTypography.bodySmall.copyWith(color: appTheme.subtleText)),
            );
          }),
          navButton(Icons.chevron_right, currentPage + 1, currentPage == totalPages),
          if (showFirstLast)
            navButton(Icons.last_page, totalPages, currentPage == totalPages),
        ],
      ),
    );
  }
}
