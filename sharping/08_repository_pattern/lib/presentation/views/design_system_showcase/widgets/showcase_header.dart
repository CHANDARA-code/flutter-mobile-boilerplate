import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/design_system/components/atoms/app_badge.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../view_models/showcase_view_model.dart';
import '../../../view_models/theme_view_model.dart';
import '../../widgets/app_language_switcher.dart';
import '../models/viewport_mode.dart';

/// Top header bar for the Showcase featuring theme toggle, viewport controls, and search filter.
class ShowcaseHeader extends StatelessWidget {

  const ShowcaseHeader({
    super.key,
    this.onBack,
  });
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final themeVm = context.watch<ThemeViewModel>();
    final showcaseVm = context.watch<ShowcaseViewModel>();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: theme.surface,
        border: Border(
          bottom: BorderSide(color: theme.cardBorder),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (onBack != null) ...[
                IconButton(
                  key: const Key('btn_showcase_back'),
                  icon: Icon(Icons.arrow_back, color: theme.text),
                  tooltip: 'Back to Application',
                  onPressed: onBack,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Icon(Icons.palette_rounded, color: theme.primary, size: 28),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      children: [
                        Text(
                          'Design System Showcase',
                          style: AppTypography.titleLarge.copyWith(
                            color: theme.text,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const AppBadge(
                          label: '54 Components',
                          variant: AppBadgeVariant.info,
                        ),
                      ],
                    ),
                    Text(
                      '7 Architectural Layers • Dynamic Themes • Viewport Simulation',
                      style: AppTypography.bodySmall.copyWith(
                        color: theme.subtleText,
                      ),
                    ),
                  ],
                ),
              ),
              // Language Switcher
              AppLanguageSwitcher(iconColor: theme.text),
              // Theme Toggle Button
              IconButton(
                key: const Key('btn_theme_toggle'),
                padding: const EdgeInsets.all(AppSpacing.xs),
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                icon: Icon(
                  themeVm.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: theme.text,
                ),
                tooltip: themeVm.isDarkMode ? 'Switch to Light Theme' : 'Switch to Dark Theme',
                onPressed: themeVm.toggleTheme,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Controls Row: Search Input & Viewport Mode Switcher
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              // Search input
              SizedBox(
                width: 260,
                child: TextField(
                  key: const Key('input_showcase_search'),
                  style: AppTypography.bodyMedium.copyWith(color: theme.text),
                  decoration: InputDecoration(
                    hintText: 'Filter components...',
                    hintStyle: AppTypography.bodyMedium.copyWith(color: theme.subtleText),
                    prefixIcon: Icon(Icons.search_rounded, size: 20, color: theme.subtleText),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    filled: true,
                    fillColor: theme.inputBackground,
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.radiusMd,
                      borderSide: BorderSide(color: theme.inputBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadius.radiusMd,
                      borderSide: BorderSide(color: theme.inputBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadius.radiusMd,
                      borderSide: BorderSide(color: theme.primary, width: 1.5),
                    ),
                  ),
                  onChanged: showcaseVm.setSearchFilter,
                ),
              ),
              // Viewport Simulator Selector Chips
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  Text(
                    'Viewport:',
                    style: AppTypography.bodySmall.copyWith(
                      color: theme.subtleText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  ...ViewportMode.values.map((mode) {
                    final isSelected = showcaseVm.viewportMode == mode;
                    return ChoiceChip(
                      key: Key('btn_viewport_${mode.name}'),
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            mode.icon,
                            size: 16,
                            color: isSelected ? Colors.white : theme.subtleText,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(mode.shortLabel),
                        ],
                      ),
                      selected: isSelected,
                      selectedColor: theme.primary,
                      backgroundColor: theme.inputBackground,
                      labelStyle: AppTypography.bodySmall.copyWith(
                        color: isSelected ? Colors.white : theme.text,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.radiusSm,
                        side: BorderSide(
                          color: isSelected ? theme.primary : theme.inputBorder,
                        ),
                      ),
                      onSelected: (_) => showcaseVm.setViewportMode(mode),
                    );
                  }),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
