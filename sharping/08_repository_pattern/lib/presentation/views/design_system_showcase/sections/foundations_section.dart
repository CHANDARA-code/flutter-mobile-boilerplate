import 'package:flutter/material.dart';
import '../../../../core/design_system/components/foundations/foundations.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/extensions/extensions.dart';
import '../data/component_snippets.dart';
import '../widgets/component_preview_card.dart';

/// Layer 1 Showcase: Foundations & Layout primitives (8 components).
class FoundationsSection extends StatefulWidget {
  const FoundationsSection({super.key});

  @override
  State<FoundationsSection> createState() => _FoundationsSectionState();
}

class _FoundationsSectionState extends State<FoundationsSection> {
  int _gridColumns = 3;
  double _aspectRatio = 16 / 9;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return ListView(
      padding: context.responsiveSpacing.pagePadding,
      children: [
        // Section Header
        Padding(
          padding: EdgeInsets.only(bottom: context.responsiveSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Layer 1: Foundations & Layout',
                style: AppTypography.titleLarge.copyWith(
                  color: theme.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '8 structural layout primitives, responsive grids, aspect ratios, safe areas, stack containers, and spacing tokens.',
                style: AppTypography.bodyMedium.copyWith(color: theme.subtleText),
              ),
            ],
          ),
        ),

        // 1. AppResponsiveLayout
        ComponentPreviewCard(
          title: 'AppResponsiveLayout',
          badgeText: 'Adaptive',
          description: 'Renders distinct layouts across Mobile (<768px), Tablet (768–1200px), and Desktop (>=1200px) breakpoints.',
          codeSnippet: ComponentSnippets.appResponsiveLayout,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: theme.inputBackground,
              borderRadius: AppRadius.radiusMd,
              border: Border.all(color: theme.inputBorder),
            ),
            child: AppResponsiveLayout(
              mobile: _buildBreakpointBadge('Mobile Layout Active (<768px)', Icons.phone_android_rounded, AppColors.cloudApiColor),
              tablet: _buildBreakpointBadge('Tablet Layout Active (768px - 1200px)', Icons.tablet_android_rounded, AppColors.ramCacheColor),
              desktop: _buildBreakpointBadge('Desktop Layout Active (>=1200px)', Icons.desktop_windows_rounded, AppColors.success),
            ),
          ),
        ),

        // 2. AppGrid
        ComponentPreviewCard(
          title: 'AppGrid',
          badgeText: 'Grid Layout',
          description: 'Responsive multi-column grid with configurable column counts, spacing, and child aspect ratio.',
          codeSnippet: ComponentSnippets.appGrid,
          actions: Wrap(
            spacing: AppSpacing.xs,
            children: [1, 2, 3, 4].map((col) {
              return ChoiceChip(
                label: Text('${col}x'),
                selected: _gridColumns == col,
                onSelected: (_) => setState(() => _gridColumns = col),
              );
            }).toList(),
          ),
          child: AppGrid(
            crossAxisCount: _gridColumns,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            childAspectRatio: 2.2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: List.generate(
              6,
              (index) => Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: theme.primary.withValues(alpha: 0.1),
                  borderRadius: AppRadius.radiusSm,
                  border: Border.all(color: theme.primary.withValues(alpha: 0.3)),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Grid Item #${index + 1}',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),

        // 3. AppSpacer
        const ComponentPreviewCard(
          title: 'AppSpacer',
          badgeText: 'Spacing Tokens',
          description: 'Token-bound vertical and horizontal spacing primitives wrapped with ExcludeSemantics.',
          codeSnippet: ComponentSnippets.appSpacer,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SpacingRow(label: 'xxs (2px)', spacer: AppSpacer.xxs()),
              _SpacingRow(label: 'xs (4px)', spacer: AppSpacer.xs()),
              _SpacingRow(label: 'sm (8px)', spacer: AppSpacer.sm()),
              _SpacingRow(label: 'md (12px)', spacer: AppSpacer.md()),
              _SpacingRow(label: 'lg (16px)', spacer: AppSpacer.lg()),
              _SpacingRow(label: 'xl (24px)', spacer: AppSpacer.xl()),
              _SpacingRow(label: 'xxl (32px)', spacer: AppSpacer.xxl()),
            ],
          ),
        ),

        // 4. AppDivider
        ComponentPreviewCard(
          title: 'AppDivider',
          badgeText: 'Rule & Separator',
          description: 'Horizontal and vertical dividers with optional centered semantic text labels.',
          codeSnippet: ComponentSnippets.appDivider,
          child: Column(
            children: [
              const Text('Standard Horizontal Divider:'),
              const AppDivider(),
              const SizedBox(height: AppSpacing.sm),
              const Text('Labeled Horizontal Divider:'),
              const AppDivider.withLabel('OR CONTINUE WITH'),
              const SizedBox(height: AppSpacing.sm),
              const Text('Vertical Divider in Row:'),
              const SizedBox(height: AppSpacing.xs),
              SizedBox(
                height: 36,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Section A', style: AppTypography.bodyMedium.copyWith(color: theme.text)),
                      const AppDivider.vertical(),
                      Text('Section B', style: AppTypography.bodyMedium.copyWith(color: theme.text)),
                      const AppDivider.vertical(),
                      Text('Section C', style: AppTypography.bodyMedium.copyWith(color: theme.text)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // 5. AppSafeAreaWrapper
        ComponentPreviewCard(
          title: 'AppSafeAreaWrapper',
          badgeText: 'Notch Safe',
          description: 'Selective edge system intrusion avoidance with background color fill support.',
          codeSnippet: ComponentSnippets.appSafeAreaWrapper,
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              color: theme.inputBackground,
              borderRadius: AppRadius.radiusMd,
              border: Border.all(color: theme.cardBorder),
            ),
            child: AppSafeAreaWrapper(
              backgroundColor: theme.primary.withValues(alpha: 0.05),
              child: Center(
                child: Text(
                  'Protected Inside Safe Area Insets',
                  style: AppTypography.bodyMedium.copyWith(
                    color: theme.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),

        // 6. AppAspectRatioContainer
        ComponentPreviewCard(
          title: 'AppAspectRatioContainer',
          badgeText: 'Clamped Ratio',
          description: 'Constrains child widget to strict aspect ratios with min/max clamping and border clipping.',
          codeSnippet: ComponentSnippets.appAspectRatioContainer,
          actions: Wrap(
            spacing: AppSpacing.xs,
            children: [
              _ratioButton('16:9', 16 / 9),
              _ratioButton('4:3', 4 / 3),
              _ratioButton('1:1', 1.0),
            ],
          ),
          child: Center(
            child: SizedBox(
              width: 240,
              child: AppAspectRatioContainer(
                aspectRatio: _aspectRatio,
                borderRadius: AppRadius.radiusMd,
                child: Container(
                  color: AppColors.cloudApiColor.withValues(alpha: 0.15),
                  alignment: Alignment.center,
                  child: Text(
                    'Ratio: ${_aspectRatio == 1.0 ? '1:1 Square' : _aspectRatio > 1.5 ? '16:9 Video' : '4:3 Photo'}',
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.cloudApiColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        // 7. AppStackBox
        ComponentPreviewCard(
          title: 'AppStackBox',
          badgeText: 'Glass & Overlay',
          description: 'Stack container supporting frosted glass aesthetics, tinted scrims, and backdrop blur filters.',
          codeSnippet: ComponentSnippets.appStackBox,
          child: SizedBox(
            height: 120,
            child: AppStackBox(
              borderRadius: AppRadius.radiusMd,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary500, AppColors.secondary500, AppColors.diskDbColor],
                    ),
                  ),
                ),
                AppStackBox.glass(
                  blurRadius: 10,
                  borderRadius: AppRadius.radiusMd,
                  children: [
                    Center(
                      child: Text(
                        'Frosted Glassmorphism Overlay',
                        style: AppTypography.titleMedium.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                          shadows: [
                            const Shadow(blurRadius: 8, color: Colors.black45),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // 8. AppSection
        ComponentPreviewCard(
          title: 'AppSection',
          badgeText: 'Semantic Block',
          description: 'Semantic content section block with header title, subtitle, trailing action, and card variant.',
          codeSnippet: ComponentSnippets.appSection,
          child: AppSection.card(
            title: 'Repository Configuration',
            subtitle: 'Manage local caching and multi-tier network synchronization policies.',
            trailing: OutlinedButton(
              onPressed: () {},
              child: const Text('Configure'),
            ),
            child: Text(
              'AppSection card layout provides cohesive visual hierarchy with standard padding, borders, and theme background styling.',
              style: AppTypography.bodyMedium.copyWith(color: theme.text),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBreakpointBadge(String text, IconData icon, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodyMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _ratioButton(String label, double ratio) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs),
      child: ChoiceChip(
        label: Text(label),
        selected: _aspectRatio == ratio,
        onSelected: (_) => setState(() => _aspectRatio = ratio),
      ),
    );
  }
}

class _SpacingRow extends StatelessWidget {
  const _SpacingRow({required this.label, required this.spacer});
  final String label;
  final Widget spacer;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: theme.subtleText,
                fontFamily: 'monospace',
              ),
            ),
          ),
          Container(
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.secondary500.withValues(alpha: 0.3),
              borderRadius: AppRadius.radiusSm,
              border: Border.all(color: AppColors.secondary500),
            ),
            child: spacer,
          ),
        ],
      ),
    );
  }
}
