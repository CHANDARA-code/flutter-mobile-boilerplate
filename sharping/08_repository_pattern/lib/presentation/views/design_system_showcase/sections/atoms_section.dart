import 'package:flutter/material.dart';
import '../../../../core/design_system/components/app_button.dart';
import '../../../../core/design_system/components/atoms/atoms.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../data/component_snippets.dart';
import '../widgets/component_preview_card.dart';

/// Layer 2 Showcase: Atoms & Basic UI Elements (8 components).
class AtomsSection extends StatefulWidget {
  const AtomsSection({super.key});

  @override
  State<AtomsSection> createState() => _AtomsSectionState();
}

class _AtomsSectionState extends State<AtomsSection> {
  bool _buttonLoading = false;
  bool _buttonDisabled = false;
  bool _showPulse = true;
  final Set<String> _selectedChips = {'Flutter', 'Dart'};
  AppStatus _selectedStatus = AppStatus.online;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Layer 2: Atoms & Elements',
                style: AppTypography.titleLarge.copyWith(
                  color: theme.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '8 fundamental building blocks: buttons, icon buttons, typography, badges, avatars, chips, status dots, and icons.',
                style: AppTypography.bodyMedium.copyWith(color: theme.subtleText),
              ),
            ],
          ),
        ),

        // 1. AppButton
        ComponentPreviewCard(
          title: 'AppButton',
          badgeText: 'Interactive Buttons',
          description: 'Primary, secondary, outline, ghost, and danger buttons across sm, md, and lg sizes.',
          codeSnippet: ComponentSnippets.appButton,
          actions: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChoiceChip(
                label: const Text('Loading'),
                selected: _buttonLoading,
                onSelected: (val) => setState(() => _buttonLoading = val),
              ),
              const SizedBox(width: AppSpacing.xs),
              ChoiceChip(
                label: const Text('Disabled'),
                selected: _buttonDisabled,
                onSelected: (val) => setState(() => _buttonDisabled = val),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AppButton(
                    label: 'Primary Button',
                    icon: const Icon(Icons.check_circle_outline, size: 16),
                    isLoading: _buttonLoading,
                    onPressed: _buttonDisabled ? null : () {},
                  ),
                  AppButton(
                    label: 'Secondary Button',
                    variant: AppButtonVariant.secondary,
                    isLoading: _buttonLoading,
                    onPressed: _buttonDisabled ? null : () {},
                  ),
                  AppButton(
                    label: 'Outline Button',
                    variant: AppButtonVariant.outline,
                    isLoading: _buttonLoading,
                    onPressed: _buttonDisabled ? null : () {},
                  ),
                  AppButton(
                    label: 'Ghost Button',
                    variant: AppButtonVariant.ghost,
                    isLoading: _buttonLoading,
                    onPressed: _buttonDisabled ? null : () {},
                  ),
                  AppButton(
                    label: 'Danger Button',
                    variant: AppButtonVariant.danger,
                    icon: const Icon(Icons.delete_outline, size: 16),
                    isLoading: _buttonLoading,
                    onPressed: _buttonDisabled ? null : () {},
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('Button Sizes (sm, md, lg):'),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AppButton(
                    label: 'Small (36px)',
                    size: AppButtonSize.sm,
                    onPressed: () {},
                  ),
                  AppButton(
                    label: 'Medium (44px)',
                    size: AppButtonSize.md,
                    onPressed: () {},
                  ),
                  AppButton(
                    label: 'Large (52px)',
                    size: AppButtonSize.lg,
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),

        // 2. AppIconButton
        ComponentPreviewCard(
          title: 'AppIconButton',
          badgeText: 'Icon Actions',
          description: 'Filled, ghost, and outline icon buttons with tooltips, semantic labels, and tap targets >= 48px.',
          codeSnippet: ComponentSnippets.appIconButton,
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppIconButton(
                icon: const Icon(Icons.favorite_rounded),
                variant: AppIconButtonVariant.filled,
                tooltip: 'Filled Icon Button',
                onPressed: () {},
              ),
              AppIconButton(
                icon: const Icon(Icons.bookmark_outline_rounded),
                variant: AppIconButtonVariant.outline,
                tooltip: 'Outline Icon Button',
                onPressed: () {},
              ),
              AppIconButton(
                icon: const Icon(Icons.share_rounded),
                variant: AppIconButtonVariant.ghost,
                tooltip: 'Ghost Icon Button',
                onPressed: () {},
              ),
              AppIconButton(
                icon: const Icon(Icons.lock_rounded),
                variant: AppIconButtonVariant.filled,
                size: AppIconButtonSize.sm,
                tooltip: 'Small Icon Button',
                onPressed: () {},
              ),
              AppIconButton(
                icon: const Icon(Icons.star_rounded),
                variant: AppIconButtonVariant.filled,
                size: AppIconButtonSize.lg,
                tooltip: 'Large Icon Button',
                onPressed: () {},
              ),
              const AppIconButton(
                icon: Icon(Icons.block_rounded),
                variant: AppIconButtonVariant.outline,
                tooltip: 'Disabled Icon Button',
                onPressed: null,
              ),
            ],
          ),
        ),

        // 3. AppText
        const ComponentPreviewCard(
          title: 'AppText',
          badgeText: 'Typography Ladder',
          description: 'Strict typography tokens dynamically resolving theme light/dark foreground colors.',
          codeSnippet: ComponentSnippets.appText,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText('Display Large — 32px Bold', variant: AppTextVariant.displayLarge),
              SizedBox(height: AppSpacing.xs),
              AppText('Title Large — 20px SemiBold', variant: AppTextVariant.titleLarge),
              SizedBox(height: AppSpacing.xs),
              AppText('Title Medium — 16px SemiBold', variant: AppTextVariant.titleMedium),
              SizedBox(height: AppSpacing.xs),
              AppText('Body Large — 16px Regular', variant: AppTextVariant.bodyLarge),
              SizedBox(height: AppSpacing.xs),
              AppText('Body Medium — 14px Regular', variant: AppTextVariant.bodyMedium),
              SizedBox(height: AppSpacing.xs),
              AppText('Body Small — 12px Regular', variant: AppTextVariant.bodySmall),
              SizedBox(height: AppSpacing.xs),
              AppText('LABEL SMALL — 10px Medium Uppercase', variant: AppTextVariant.labelSmall),
            ],
          ),
        ),

        // 4. AppBadge
        const ComponentPreviewCard(
          title: 'AppBadge',
          badgeText: 'Status & Cache Tags',
          description: 'Pill badges representing semantic status and multi-tier telemetry (RAM L1, Disk L2, Cloud L3).',
          codeSnippet: ComponentSnippets.appBadge,
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppBadge(label: 'Neutral', variant: AppBadgeVariant.neutral),
              AppBadge(label: 'Success', variant: AppBadgeVariant.success),
              AppBadge(label: 'Warning', variant: AppBadgeVariant.warning),
              AppBadge(label: 'Error', variant: AppBadgeVariant.error),
              AppBadge(label: 'Info', variant: AppBadgeVariant.info),
              AppBadge(label: 'L1 RAM Cache', variant: AppBadgeVariant.ram),
              AppBadge(label: 'L2 Disk Cache', variant: AppBadgeVariant.disk),
              AppBadge(label: 'L3 Cloud API', variant: AppBadgeVariant.cloud),
            ],
          ),
        ),

        // 5. AppAvatar
        ComponentPreviewCard(
          title: 'AppAvatar',
          badgeText: 'User Profile',
          description: 'Circular user avatar supporting 5 sizes (xs 24px to xl 72px) with image and initials fallbacks.',
          codeSnippet: ComponentSnippets.appAvatar,
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const AppAvatar(initials: 'XS', size: AppAvatarSize.xs),
              const AppAvatar(initials: 'SM', size: AppAvatarSize.sm),
              const AppAvatar(initials: 'MD', size: AppAvatarSize.md),
              const AppAvatar(initials: 'LG', size: AppAvatarSize.lg),
              const AppAvatar(initials: 'XL', size: AppAvatarSize.xl),
              AppAvatar(
                initials: 'FL',
                size: AppAvatarSize.lg,
                backgroundColor: AppColors.secondary500,
                onTap: () {},
              ),
            ],
          ),
        ),

        // 6. AppChip
        ComponentPreviewCard(
          title: 'AppChip',
          badgeText: 'Filter & Action Chips',
          description: 'Pill chips supporting soft, outlined, and filled styles with multi-select and delete callbacks.',
          codeSnippet: ComponentSnippets.appChip,
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: ['Flutter', 'Dart', 'Design System', 'Repository Pattern', 'SQLite', 'Dio'].map((label) {
              final isSelected = _selectedChips.contains(label);
              return AppChip(
                label: label,
                variant: AppChipVariant.soft,
                selected: isSelected,
                leadingIcon: isSelected ? const Icon(Icons.check, size: 14) : null,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedChips.add(label);
                    } else {
                      _selectedChips.remove(label);
                    }
                  });
                },
                onDeleted: () {
                  setState(() => _selectedChips.remove(label));
                },
              );
            }).toList(),
          ),
        ),

        // 7. AppStatusDot
        ComponentPreviewCard(
          title: 'AppStatusDot',
          badgeText: 'Live Indicator',
          description: 'Real-time status indicators (online, offline, away, busy, unknown) with radar pulse ring animation.',
          codeSnippet: ComponentSnippets.appStatusDot,
          actions: ChoiceChip(
            label: const Text('Pulse'),
            selected: _showPulse,
            onSelected: (val) => setState(() => _showPulse = val),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.xl,
                runSpacing: AppSpacing.md,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: AppStatus.values.map((status) {
                  return InkWell(
                    onTap: () => setState(() => _selectedStatus = status),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppStatusDot(
                          status: status,
                          showPulse: _showPulse && status == AppStatus.online,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          status.name.toUpperCase(),
                          style: AppTypography.bodySmall.copyWith(
                            color: theme.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Selected Status: ${_selectedStatus.name.toUpperCase()}',
                style: AppTypography.bodySmall.copyWith(color: theme.subtleText),
              ),
            ],
          ),
        ),

        // 8. AppIcon
        ComponentPreviewCard(
          title: 'AppIcon',
          badgeText: 'Semantic Icons',
          description: 'Accessibility-wrapped IconData rendering with dynamic theme color fallback.',
          codeSnippet: ComponentSnippets.appIcon,
          child: Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.md,
            children: [
              AppIcon(Icons.dashboard_rounded, size: 28, color: theme.primary, semanticsLabel: 'Dashboard'),
              const AppIcon(Icons.layers_rounded, size: 28, color: AppColors.secondary500, semanticsLabel: 'Layers'),
              const AppIcon(Icons.cloud_done_rounded, size: 28, color: AppColors.success, semanticsLabel: 'Cloud'),
              const AppIcon(Icons.storage_rounded, size: 28, color: AppColors.diskDbColor, semanticsLabel: 'Storage'),
              const AppIcon(Icons.memory_rounded, size: 28, color: AppColors.ramCacheColor, semanticsLabel: 'Memory'),
              const AppIcon(Icons.security_rounded, size: 28, color: AppColors.error, semanticsLabel: 'Security'),
            ],
          ),
        ),
      ],
    );
  }
}
