import 'package:flutter/material.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../models/showcase_category.dart';

/// Bottom horizontal category bar for mobile viewports.
class ShowcaseBottomNav extends StatelessWidget {

  const ShowcaseBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onCategorySelected,
  });
  final int selectedIndex;
  final ValueChanged<int> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      decoration: BoxDecoration(
        color: theme.surface,
        border: Border(
          top: BorderSide(color: theme.cardBorder),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ShowcaseCategory.values.map((cat) {
              final isSelected = selectedIndex == cat.index;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                child: Material(
                  color: isSelected ? theme.primary : theme.inputBackground,
                  borderRadius: AppRadius.radiusFull,
                  child: InkWell(
                    borderRadius: AppRadius.radiusFull,
                    onTap: () => onCategorySelected(cat.index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            cat.icon,
                            size: 16,
                            color: isSelected ? AppColors.white : theme.subtleText,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            cat.shortLabel,
                            style: AppTypography.bodySmall.copyWith(
                              color: isSelected ? AppColors.white : theme.text,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
