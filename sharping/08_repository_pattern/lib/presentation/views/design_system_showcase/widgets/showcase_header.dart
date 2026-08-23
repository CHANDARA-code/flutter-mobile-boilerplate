import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../view_models/showcase_view_model.dart';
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
    final showcaseVm = context.watch<ShowcaseViewModel>();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: theme.surface,
        border: Border(
          bottom: BorderSide(color: theme.cardBorder),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (onBack != null) ...[
                IconButton(
                  key: const Key('btn_showcase_back'),
                  icon: Icon(Icons.arrow_back, color: theme.text),
                  tooltip: 'Back to Application',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 32, minHeight: 32),
                  onPressed: onBack,
                ),
                const SizedBox(width: AppSpacing.xxs),
              ],
              Icon(Icons.palette_rounded, color: theme.primary, size: 24),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Design System Showcase',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMedium.copyWith(
                        color: theme.text,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '54 Components • 7 Layers',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: theme.subtleText,
                        fontSize: 11,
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
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: Icon(
                  context.isDarkMode
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                  color: theme.text,
                ),
                tooltip: context.isDarkMode
                    ? 'Switch to Light Theme'
                    : 'Switch to Dark Theme',
                onPressed: context.toggleTheme,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          // Controls Row: Search Input & Viewport Mode Switcher
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Search input
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
                child: TextField(
                  key: const Key('input_showcase_search'),
                  style: AppTypography.bodyMedium.copyWith(color: theme.text),
                  decoration: InputDecoration(
                    hintText: 'Filter components...',
                    hintStyle: AppTypography.bodyMedium
                        .copyWith(color: theme.subtleText),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: theme.subtleText,
                    ),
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
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Text(
                      'Viewport:',
                      style: AppTypography.bodySmall.copyWith(
                        color: theme.subtleText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    ...ViewportMode.values.map((mode) {
                      final isSelected = showcaseVm.viewportMode == mode;
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: ChoiceChip(
                          key: Key('btn_viewport_${mode.name}'),
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                mode.icon,
                                size: 16,
                                color: isSelected
                                    ? Colors.white
                                    : theme.subtleText,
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
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.radiusSm,
                            side: BorderSide(
                              color: isSelected
                                  ? theme.primary
                                  : theme.inputBorder,
                            ),
                          ),
                          onSelected: (_) => showcaseVm.setViewportMode(mode),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
