import 'package:flutter/material.dart';
import '../../../../core/design_system/components/feedback/feedback.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/extensions/extensions.dart';
import '../data/component_snippets.dart';
import '../widgets/component_preview_card.dart';

/// Layer 5 Showcase: Feedback & Status indicators (8 components).
class FeedbackSection extends StatefulWidget {
  const FeedbackSection({super.key});

  @override
  State<FeedbackSection> createState() => _FeedbackSectionState();
}

class _FeedbackSectionState extends State<FeedbackSection> {
  double _progressValue = 0.65;
  bool _indeterminate = false;
  bool _alertDismissed = false;
  String _lastFeedbackLog = 'No events triggered yet.';

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return ListView(
      padding: context.responsiveSpacing.pagePadding,
      children: [
        // Header
        Padding(
          padding: EdgeInsets.only(bottom: context.responsiveSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Layer 5: Feedback & Status',
                style: AppTypography.titleLarge.copyWith(
                  color: theme.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '8 feedback mechanisms: spinners, progress bars, snackbar toasts, shimmer skeletons, alert banners, empty & error states, and radar pulses.',
                style: AppTypography.bodyMedium.copyWith(color: theme.subtleText),
              ),
            ],
          ),
        ),

        // 1. AppToastSnackbar
        ComponentPreviewCard(
          title: 'AppToastSnackbar',
          badgeText: 'Floating Toasts',
          description: 'Triggerable toast notifications supporting success, error, warning, and info types with action callbacks.',
          codeSnippet: ComponentSnippets.appToastSnackbar,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  ElevatedButton.icon(
                    key: const Key('btn_toast_success'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, foregroundColor: Colors.white),
                    icon: const Icon(Icons.check_circle_outline, size: 16),
                    label: const Text('Success Toast'),
                    onPressed: () {
                      setState(() => _lastFeedbackLog = 'Success Toast Triggered');
                      AppToastSnackbar.show(
                        context,
                        message: 'Entity successfully persisted to L2 SQLite cache!',
                        type: AppToastType.success,
                      );
                    },
                  ),
                  ElevatedButton.icon(
                    key: const Key('btn_toast_error'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
                    icon: const Icon(Icons.error_outline, size: 16),
                    label: const Text('Error Toast'),
                    onPressed: () {
                      setState(() => _lastFeedbackLog = 'Error Toast Triggered');
                      AppToastSnackbar.show(
                        context,
                        message: 'Network synchronization timed out after 10 seconds.',
                        type: AppToastType.error,
                      );
                    },
                  ),
                  ElevatedButton.icon(
                    key: const Key('btn_toast_warning'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.warning, foregroundColor: Colors.white),
                    icon: const Icon(Icons.warning_amber_outlined, size: 16),
                    label: const Text('Warning Toast'),
                    onPressed: () {
                      setState(() => _lastFeedbackLog = 'Warning Toast Triggered');
                      AppToastSnackbar.show(
                        context,
                        message: 'Operating in Offline Mode (L3 cloud unavailable).',
                        type: AppToastType.warning,
                      );
                    },
                  ),
                  ElevatedButton.icon(
                    key: const Key('btn_toast_info'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.info, foregroundColor: Colors.white),
                    icon: const Icon(Icons.info_outline, size: 16),
                    label: const Text('Info Toast'),
                    onPressed: () {
                      setState(() => _lastFeedbackLog = 'Info Toast Triggered');
                      AppToastSnackbar.show(
                        context,
                        message: 'Refreshed 25 posts from repository memory tier.',
                        type: AppToastType.info,
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Status: $_lastFeedbackLog',
                style: AppTypography.bodySmall.copyWith(color: theme.subtleText),
              ),
            ],
          ),
        ),

        // 2. AppProgressBar
        ComponentPreviewCard(
          title: 'AppProgressBar',
          badgeText: 'Progress Bar',
          description: 'Linear progress bar supporting determinate values with percentage label, or animated indeterminate loading.',
          codeSnippet: ComponentSnippets.appProgressBar,
          actions: ChoiceChip(
            label: const Text('Indeterminate'),
            selected: _indeterminate,
            onSelected: (val) => setState(() => _indeterminate = val),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppProgressBar(
                label: 'Cache Synchronization Progress',
                value: _indeterminate ? null : _progressValue,
                showPercentage: !_indeterminate,
                height: 10,
              ),
              if (!_indeterminate) ...[
                const SizedBox(height: AppSpacing.md),
                Slider(
                  value: _progressValue,
                  onChanged: (val) => setState(() => _progressValue = val),
                ),
              ],
            ],
          ),
        ),

        // 3. AppSpinner
        const ComponentPreviewCard(
          title: 'AppSpinner',
          badgeText: 'Loading Spinners',
          description: 'Circular animated activity indicators across small (16px), medium (32px), and large (48px) dimensions.',
          codeSnippet: ComponentSnippets.appSpinner,
          child: Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppSpinner(size: AppSpinnerSize.sm),
                  SizedBox(height: AppSpacing.xs),
                  Text('Small (16px)'),
                ],
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppSpinner(size: AppSpinnerSize.md),
                  SizedBox(height: AppSpacing.xs),
                  Text('Medium (32px)'),
                ],
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppSpinner(size: AppSpinnerSize.lg),
                  SizedBox(height: AppSpacing.xs),
                  Text('Large (48px)'),
                ],
              ),
            ],
          ),
        ),

        // 4. AppAlertBanner
        ComponentPreviewCard(
          title: 'AppAlertBanner',
          badgeText: 'Alert Banners',
          description: 'Alert container cards with colored accent border stripes, type icons, description text, and dismiss actions.',
          codeSnippet: ComponentSnippets.appAlertBanner,
          actions: _alertDismissed
              ? TextButton(
                  onPressed: () => setState(() => _alertDismissed = false),
                  child: const Text('Restore Banner'),
                )
              : null,
          child: Column(
            children: [
              if (!_alertDismissed)
                AppAlertBanner(
                  type: AppAlertType.success,
                  title: 'Database Schema Migrated',
                  description: 'SQLite tables updated to version 3 with zero data loss.',
                  onDismiss: () => setState(() => _alertDismissed = true),
                ),
              const SizedBox(height: AppSpacing.sm),
              const AppAlertBanner(
                type: AppAlertType.warning,
                title: 'High Cache Memory Utilization',
                description: 'L1 RAM cache has reached 90% capacity (180 MB used).',
              ),
              const SizedBox(height: AppSpacing.sm),
              const AppAlertBanner(
                type: AppAlertType.error,
                title: 'Cloud Network Unreachable',
                description: 'Failed to establish TLS handshake with api.example.com.',
              ),
            ],
          ),
        ),

        // 5. AppSkeletonLoader
        const ComponentPreviewCard(
          title: 'AppSkeletonLoader',
          badgeText: 'Shimmer Skeletons',
          description: 'Smooth shimmer skeleton loaders for cards, multiline text blocks, and user avatar placeholders.',
          codeSnippet: ComponentSnippets.appSkeletonLoader,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSkeletonAvatar(size: 48),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppSkeletonText(
                  lines: 3,
                  lineHeight: 12,
                  spacing: 6,
                  lastLineWidth: 0.5,
                ),
              ),
            ],
          ),
        ),

        // 6. AppPulseIndicator
        const ComponentPreviewCard(
          title: 'AppPulseIndicator',
          badgeText: 'Radar Dot',
          description: 'Live radar pulsing dot with animated scaling and opacity fade ring effects.',
          codeSnippet: ComponentSnippets.appPulseIndicator,
          child: Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppPulseIndicator(color: AppColors.success, size: 14),
                  SizedBox(width: AppSpacing.xs),
                  Flexible(child: Text('Active Service (Online)')),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppPulseIndicator(color: AppColors.cloudApiColor, size: 14),
                  SizedBox(width: AppSpacing.xs),
                  Flexible(child: Text('Cloud Stream Syncing')),
                ],
              ),
            ],
          ),
        ),

        // 7. AppEmptyStateView
        ComponentPreviewCard(
          title: 'AppEmptyStateView',
          badgeText: 'Empty State',
          description: 'Centered empty view with illustration icon, title, description, and primary CTA action button.',
          codeSnippet: ComponentSnippets.appEmptyStateView,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.inputBackground,
              borderRadius: AppRadius.radiusMd,
              border: Border.all(color: theme.inputBorder),
            ),
            child: AppEmptyStateView(
              icon: Icons.inventory_2_outlined,
              title: 'No Cached Entities Found',
              description: 'The local repository cache is currently empty. Tap below to fetch remote entries.',
              action: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.cloud_download_outlined),
                label: const Text('Fetch Remote Posts'),
              ),
            ),
          ),
        ),

        // 8. AppErrorStateView
        ComponentPreviewCard(
          title: 'AppErrorStateView',
          badgeText: 'Error View',
          description: 'Error feedback layout with icon, descriptive message, debug snippet box, and retry button.',
          codeSnippet: ComponentSnippets.appErrorStateView,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.inputBackground,
              borderRadius: AppRadius.radiusMd,
              border: Border.all(color: theme.inputBorder),
            ),
            child: AppErrorStateView(
              title: 'Failed to Query Post Repository',
              description: 'An unexpected SQLite exception occurred while querying table "posts".',
              onRetry: () {
                setState(() => _lastFeedbackLog = 'Retry button tapped on AppErrorStateView');
              },
            ),
          ),
        ),
      ],
    );
  }
}
