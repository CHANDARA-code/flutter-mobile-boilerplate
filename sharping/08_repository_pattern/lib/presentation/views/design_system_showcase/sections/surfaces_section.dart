import 'package:flutter/material.dart';
import '../../../../core/design_system/components/surfaces/surfaces.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/extensions/extensions.dart';
import '../data/component_snippets.dart';
import '../widgets/component_preview_card.dart';

/// Layer 6 Showcase: Surfaces & Overlays (7 components).
class SurfacesSection extends StatefulWidget {
  const SurfacesSection({super.key});

  @override
  State<SurfacesSection> createState() => _SurfacesSectionState();
}

class _SurfacesSectionState extends State<SurfacesSection> {
  double _cardElevation = 2.0;
  bool _accordionExpanded = false;
  String _lastSurfaceEvent = 'Ready';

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
                'Layer 6: Surfaces & Overlays',
                style: AppTypography.titleLarge.copyWith(
                  color: theme.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '7 container and overlay elements: styled cards, modal popups, draggable bottom sheets, accordions, popovers, slide drawers, and sticky headers.',
                style:
                    AppTypography.bodyMedium.copyWith(color: theme.subtleText),
              ),
            ],
          ),
        ),

        // Event Log
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: theme.inputBackground,
              borderRadius: AppRadius.radiusSm,
              border: Border.all(color: theme.inputBorder),
            ),
            child: Text(
              'Last Overlay Interaction: $_lastSurfaceEvent',
              style: AppTypography.bodySmall
                  .copyWith(color: theme.primary, fontWeight: FontWeight.w600),
            ),
          ),
        ),

        // 1. AppCard
        ComponentPreviewCard(
          title: 'AppCard',
          badgeText: 'Card Surface',
          description:
              'Themed surface container with optional header, footer, custom elevation shadows, and ink tap effect.',
          codeSnippet: ComponentSnippets.appCard,
          actions: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              Text('Elevation: ${_cardElevation.toInt()}'),
              SizedBox(
                width: 90,
                child: Slider(
                  value: _cardElevation,
                  min: 0,
                  max: 8,
                  divisions: 4,
                  onChanged: (val) => setState(() => _cardElevation = val),
                ),
              ),
            ],
          ),
          child: AppCard(
            elevation: _cardElevation,
            header: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Repository Cache Card Header',
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMedium.copyWith(
                      color: theme.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(Icons.more_horiz, color: theme.subtleText),
              ],
            ),
            footer: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                TextButton(onPressed: () {}, child: const Text('Dismiss')),
                ElevatedButton(
                  onPressed: () => setState(
                    () => _lastSurfaceEvent = 'Card action confirmed',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Confirm'),
                ),
              ],
            ),
            child: Text(
              'AppCard provides consistent margins, border radiuses, and shadow elevations conforming strictly to atomic design tokens.',
              style: AppTypography.bodyMedium.copyWith(color: theme.text),
            ),
          ),
        ),

        // 2. AppModalDialog Trigger
        ComponentPreviewCard(
          title: 'AppModalDialog',
          badgeText: 'Modal Popup',
          description:
              'Constrained dialog popup with header, scrollable content area, divider lines, close button, and action buttons.',
          codeSnippet: ComponentSnippets.appModalDialog,
          child: ElevatedButton.icon(
            key: const Key('btn_open_modal_dialog'),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.primary,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open Modal Dialog'),
            onPressed: () {
              AppModalDialog.show<void>(
                context,
                title: 'Clear L1 Memory Cache?',
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'This will evict all 50 active post entities currently stored in transient memory. Subsequent reads will cascade to the local L2 SQLite database.',
                      style:
                          AppTypography.bodyMedium.copyWith(color: theme.text),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      setState(() => _lastSurfaceEvent = 'Modal Cancelled');
                    },
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      setState(
                        () => _lastSurfaceEvent =
                            'Modal Confirmed (Cache Cleared)',
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Evict Cache'),
                  ),
                ],
              );
            },
          ),
        ),

        // 3. AppBottomSheet Trigger
        ComponentPreviewCard(
          title: 'AppBottomSheet',
          badgeText: 'Draggable Sheet',
          description:
              'Draggable scrollable bottom sheet with top drag handle, header title, and scrollable content view.',
          codeSnippet: ComponentSnippets.appBottomSheet,
          child: ElevatedButton.icon(
            key: const Key('btn_open_bottom_sheet'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary500,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.vertical_align_bottom_rounded),
            label: const Text('Open Bottom Sheet'),
            onPressed: () {
              setState(() => _lastSurfaceEvent = 'Bottom Sheet Opened');
              AppBottomSheet.show<void>(
                context,
                title: 'Repository Telemetry Settings',
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.memory_rounded,
                        color: AppColors.ramCacheColor,
                      ),
                      title: Text('RAM Cache TTL (Seconds)'),
                      subtitle: Text('Default 30 seconds'),
                      trailing: Text(
                        '30s',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.storage_rounded,
                        color: AppColors.diskDbColor,
                      ),
                      title: Text('SQLite Persistence Engine'),
                      subtitle: Text('Active database table: posts_v1'),
                      trailing:
                          Icon(Icons.check_circle, color: AppColors.success),
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.cloud_sync_outlined,
                        color: AppColors.cloudApiColor,
                      ),
                      title: Text('Dio REST Interceptor'),
                      subtitle: Text('Logging & token telemetry enabled'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        // 4. AppDrawerModal Trigger
        ComponentPreviewCard(
          title: 'AppDrawerModal',
          badgeText: 'Slide Drawer',
          description:
              'Side-entry drawer modal supporting left (start) and right (end) slide-in transitions with backdrop scrim.',
          codeSnippet: ComponentSnippets.appDrawerModal,
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              ElevatedButton.icon(
                key: const Key('btn_open_start_drawer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.inputBackground,
                  foregroundColor: theme.text,
                ),
                icon: const Icon(Icons.menu_open_rounded),
                label: const Text(
                  'Open Left Drawer',
                  overflow: TextOverflow.ellipsis,
                ),
                onPressed: () {
                  setState(() => _lastSurfaceEvent = 'Left Drawer Opened');
                  AppDrawerModal.show(
                    context,
                    title: 'Repository Navigation',
                    anchor: AppDrawerAnchor.start,
                    child: ListView(
                      shrinkWrap: true,
                      children: const [
                        ListTile(
                          leading: Icon(Icons.dashboard_outlined),
                          title: Text('Dashboard'),
                        ),
                        ListTile(
                          leading: Icon(Icons.sync_outlined),
                          title: Text('Sync Center'),
                        ),
                        ListTile(
                          leading: Icon(Icons.history_outlined),
                          title: Text('Audit Trail'),
                        ),
                      ],
                    ),
                  );
                },
              ),
              ElevatedButton.icon(
                key: const Key('btn_open_end_drawer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.inputBackground,
                  foregroundColor: theme.text,
                ),
                icon: const Icon(Icons.settings_outlined),
                label: const Text(
                  'Open Right Drawer',
                  overflow: TextOverflow.ellipsis,
                ),
                onPressed: () {
                  setState(() => _lastSurfaceEvent = 'Right Drawer Opened');
                  AppDrawerModal.show(
                    context,
                    title: 'Inspector & Config',
                    anchor: AppDrawerAnchor.end,
                    child: ListView(
                      shrinkWrap: true,
                      children: const [
                        ListTile(
                          leading: Icon(Icons.palette_outlined),
                          title: Text('Theme Customizer'),
                        ),
                        ListTile(
                          leading: Icon(Icons.security_outlined),
                          title: Text('Security Policies'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        // 5. AppAccordionCollapse
        ComponentPreviewCard(
          title: 'AppAccordionCollapse',
          badgeText: 'Collapsible FAQ',
          description:
              'Expandable/collapsible card with animated rotating chevron and smooth height factor transition.',
          codeSnippet: ComponentSnippets.appAccordionCollapse,
          child: AppAccordionCollapse(
            title: 'How does the multi-tier caching cascade operate?',
            subtitle: 'L1 RAM ➔ L2 SQLite ➔ L3 Dio Cloud',
            initiallyExpanded: _accordionExpanded,
            onExpansionChanged: (expanded) {
              setState(() {
                _accordionExpanded = expanded;
                _lastSurfaceEvent =
                    'Accordion ${expanded ? "Expanded" : "Collapsed"}';
              });
            },
            child: Text(
              '1. L1 RAM Cache: Instantly returns cached entities in memory if within the 30-second TTL window.\n\n'
              '2. L2 SQLite Disk: If RAM cache misses or expires, entities are retrieved from local disk persistence.\n\n'
              '3. L3 Cloud REST API: If local data is absent or force-refresh is requested, Dio executes a remote HTTP fetch.',
              style: AppTypography.bodySmall.copyWith(color: theme.text),
            ),
          ),
        ),

        // 6. AppPopoverMenu
        ComponentPreviewCard(
          title: 'AppPopoverMenu',
          badgeText: 'Context Menu',
          description:
              'Context popup menu with custom anchor child, destructive styling, icons, and item actions.',
          codeSnippet: ComponentSnippets.appPopoverMenu,
          child: FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: AppPopoverMenu(
              tooltip: 'Post Entity Actions',
              items: [
                AppPopoverMenuItem(
                  label: 'Edit Post',
                  icon: Icons.edit_outlined,
                  onTap: () => setState(
                    () => _lastSurfaceEvent = 'Popover: Edit tapped',
                  ),
                ),
                AppPopoverMenuItem(
                  label: 'Duplicate Entity',
                  icon: Icons.copy_outlined,
                  onTap: () => setState(
                    () => _lastSurfaceEvent = 'Popover: Duplicate tapped',
                  ),
                ),
                AppPopoverMenuItem(
                  label: 'Delete Entity',
                  icon: Icons.delete_outline,
                  isDestructive: true,
                  onTap: () => setState(
                    () => _lastSurfaceEvent = 'Popover: Delete tapped',
                  ),
                ),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: theme.inputBackground,
                  borderRadius: AppRadius.radiusMd,
                  border: Border.all(color: theme.inputBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Context Options',
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppTypography.bodyMedium.copyWith(color: theme.text),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(Icons.more_vert, size: 18, color: theme.subtleText),
                  ],
                ),
              ),
            ),
          ),
        ),

        // 7. AppStickyHeader
        ComponentPreviewCard(
          title: 'AppStickyHeader',
          badgeText: 'Sticky Sliver',
          description:
              'Scroll view pinning a custom header sliver at top with elevation shadow during scroll.',
          codeSnippet: ComponentSnippets.appStickyHeader,
          child: Container(
            height: 180,
            decoration: BoxDecoration(
              borderRadius: AppRadius.radiusMd,
              border: Border.all(color: theme.cardBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: AppStickyHeader(
              header: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                color: theme.surface,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Icon(
                      Icons.push_pin_rounded,
                      size: 18,
                      color: theme.primary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        'Pinned Sticky Header',
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium.copyWith(
                          color: theme.text,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              body: Column(
                children: List.generate(8, (idx) {
                  return ListTile(
                    dense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    title: Text(
                      'Item #${idx + 1}',
                      style:
                          AppTypography.bodySmall.copyWith(color: theme.text),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
