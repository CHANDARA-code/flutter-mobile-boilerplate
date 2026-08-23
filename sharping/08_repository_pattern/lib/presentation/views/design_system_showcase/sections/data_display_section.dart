import 'package:flutter/material.dart';
import '../../../../core/design_system/components/app_badge.dart';
import '../../../../core/design_system/components/data_display/data_display.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/extensions/extensions.dart';
import '../data/component_snippets.dart';
import '../widgets/component_preview_card.dart';

class _SamplePostRow {
  const _SamplePostRow({
    required this.id,
    required this.title,
    required this.author,
    required this.cacheTier,
    required this.reads,
  });

  final int id;
  final String title;
  final String author;
  final String cacheTier;
  final int reads;
}

/// Layer 7 Showcase: Data Display & Metrics (6 components).
class DataDisplaySection extends StatefulWidget {
  const DataDisplaySection({super.key});

  @override
  State<DataDisplaySection> createState() => _DataDisplaySectionState();
}

class _DataDisplaySectionState extends State<DataDisplaySection> {
  int _sortColIndex = 0;
  bool _sortAscending = true;
  String _selectedTreeNode = 'None';
  String _lastDataEvent = 'Ready';

  final List<_SamplePostRow> _posts = [
    const _SamplePostRow(id: 101, title: 'Clean Architecture with Repositories', author: 'Alex Chen', cacheTier: 'L1 RAM', reads: 1420),
    const _SamplePostRow(id: 102, title: 'Offline-First SQLite Cache Strategies', author: 'Sarah Jenkins', cacheTier: 'L2 Disk', reads: 2850),
    const _SamplePostRow(id: 103, title: 'REST API Synchronization with Dio', author: 'David Kumar', cacheTier: 'L3 Cloud', reads: 980),
    const _SamplePostRow(id: 104, title: 'Enterprise Flutter Theme Extensions', author: 'Emma Watson', cacheTier: 'L1 RAM', reads: 3200),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    final sortedPosts = List<_SamplePostRow>.from(_posts);
    if (_sortColIndex == 0) {
      sortedPosts.sort((a, b) => _sortAscending ? a.id.compareTo(b.id) : b.id.compareTo(a.id));
    } else if (_sortColIndex == 1) {
      sortedPosts.sort((a, b) => _sortAscending ? a.title.compareTo(b.title) : b.title.compareTo(a.title));
    } else if (_sortColIndex == 4) {
      sortedPosts.sort((a, b) => _sortAscending ? a.reads.compareTo(b.reads) : b.reads.compareTo(a.reads));
    }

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
                'Layer 7: Data Display & Metrics',
                style: AppTypography.titleLarge.copyWith(
                  color: theme.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '6 data presentation primitives: sortable data tables, virtualized lists, contextual tooltips, image carousels, expandable tree views, and metric KPI tiles.',
                style: AppTypography.bodyMedium.copyWith(color: theme.subtleText),
              ),
            ],
          ),
        ),

        // Event Feedback Banner
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              color: theme.inputBackground,
              borderRadius: AppRadius.radiusSm,
              border: Border.all(color: theme.inputBorder),
            ),
            child: Text(
              'Data Event: $_lastDataEvent',
              style: AppTypography.bodySmall.copyWith(color: theme.primary, fontWeight: FontWeight.w600),
            ),
          ),
        ),

        // 1. AppStatTile (KPI Metric Cards)
        ComponentPreviewCard(
          title: 'AppStatTile',
          badgeText: 'KPI Metrics',
          description: 'Key performance metric cards with value, trend indicators (up, down, neutral), subtitle, and badge icons.',
          codeSnippet: ComponentSnippets.appStatTile,
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              SizedBox(
                width: 220,
                child: AppStatTile(
                  label: 'RAM Cache Hits',
                  value: '94.8%',
                  trend: AppStatTrend.up,
                  trendLabel: '+4.2%',
                  subtitle: 'vs previous hour',
                  icon: Icons.memory_rounded,
                  accentColor: AppColors.ramCacheColor,
                  onTap: () => setState(() => _lastDataEvent = 'RAM Stat Tile Tapped'),
                ),
              ),
              SizedBox(
                width: 220,
                child: AppStatTile(
                  label: 'Disk Sync Time',
                  value: '12ms',
                  trend: AppStatTrend.down,
                  trendLabel: '-3ms',
                  subtitle: 'SQLite persistence',
                  icon: Icons.storage_rounded,
                  accentColor: AppColors.diskDbColor,
                  onTap: () => setState(() => _lastDataEvent = 'Disk Stat Tile Tapped'),
                ),
              ),
              SizedBox(
                width: 220,
                child: AppStatTile(
                  label: 'Cloud Errors',
                  value: '0',
                  trend: AppStatTrend.neutral,
                  trendLabel: '0.0%',
                  subtitle: 'L3 Dio REST API',
                  icon: Icons.cloud_done_rounded,
                  accentColor: AppColors.success,
                  onTap: () => setState(() => _lastDataEvent = 'Cloud Stat Tile Tapped'),
                ),
              ),
            ],
          ),
        ),

        // 2. AppDataTable
        ComponentPreviewCard(
          title: 'AppDataTable',
          badgeText: 'Sortable Table',
          description: 'Data table supporting sortable column headers, custom cell builders, alternating row striping, and row tap handlers.',
          codeSnippet: ComponentSnippets.appDataTable,
          child: AppDataTable<_SamplePostRow>(
            sortColumnIndex: _sortColIndex,
            sortAscending: _sortAscending,
            onSort: (colIdx, asc) {
              setState(() {
                _sortColIndex = colIdx;
                _sortAscending = asc;
                _lastDataEvent = 'Table sorted by column #$colIdx (${asc ? "ASC" : "DESC"})';
              });
            },
            onRowTap: (row) {
              setState(() => _lastDataEvent = 'Table row selected: "${row.title}" (ID: ${row.id})');
            },
            columns: [
              AppDataColumn<_SamplePostRow>(
                label: 'ID',
                width: 80,
                sortable: true,
                cellBuilder: (r) => Text('#${r.id}', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
              ),
              AppDataColumn<_SamplePostRow>(
                label: 'Post Title',
                sortable: true,
                cellBuilder: (r) => Text(r.title, style: AppTypography.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              AppDataColumn<_SamplePostRow>(
                label: 'Author',
                width: 120,
                cellBuilder: (r) => Text(r.author, style: AppTypography.bodySmall),
              ),
              AppDataColumn<_SamplePostRow>(
                label: 'Cache Tier',
                width: 140,
                cellBuilder: (r) => AppBadge(
                  label: r.cacheTier,
                  variant: r.cacheTier.contains('RAM')
                      ? AppBadgeVariant.ram
                      : r.cacheTier.contains('Disk')
                          ? AppBadgeVariant.disk
                          : AppBadgeVariant.cloud,
                ),
              ),
              AppDataColumn<_SamplePostRow>(
                label: 'Reads',
                width: 80,
                alignment: Alignment.centerRight,
                sortable: true,
                cellBuilder: (r) => Text('${r.reads}', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
              ),
            ],
            rows: sortedPosts,
          ),
        ),

        // 3. AppCarouselSlider
        ComponentPreviewCard(
          title: 'AppCarouselSlider',
          badgeText: 'Interactive Slider',
          description: 'Swipeable card carousel with left/right overlay buttons and animated bottom page indicator pills.',
          codeSnippet: ComponentSnippets.appCarouselSlider,
          child: AppCarouselSlider(
            height: 180,
            showIndicators: true,
            showArrows: true,
            items: [
              _buildCarouselSlide('Architecture Tier 1: In-Memory RAM', 'Sub-millisecond access for fast interactive post retrieval.', AppColors.ramCacheColor),
              _buildCarouselSlide('Architecture Tier 2: SQLite Disk', 'Durable local cache surviving app process termination.', AppColors.diskDbColor),
              _buildCarouselSlide('Architecture Tier 3: Dio Cloud REST', 'Cloud gateway with automated Bearer authentication interceptors.', AppColors.cloudApiColor),
            ],
            onPageChanged: (idx) => setState(() => _lastDataEvent = 'Carousel slid to item #${idx + 1}'),
          ),
        ),

        // 4. AppTreeView
        ComponentPreviewCard(
          title: 'AppTreeView',
          badgeText: 'Hierarchical Tree',
          description: 'Expandable hierarchical tree widget with rotating chevrons, nested folder nodes, and node selection.',
          codeSnippet: ComponentSnippets.appTreeView,
          child: Container(
            decoration: BoxDecoration(
              color: theme.inputBackground,
              borderRadius: AppRadius.radiusMd,
              border: Border.all(color: theme.inputBorder),
            ),
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: AppTreeView<String>(
              selectedValue: _selectedTreeNode,
              onNodeTap: (node) {
                setState(() {
                  _selectedTreeNode = node.value;
                  _lastDataEvent = 'Tree Node Tapped: "${node.label}"';
                });
              },
              nodes: const [
                AppTreeNode<String>(
                  label: 'lib/core/design_system',
                  value: 'ds_root',
                  icon: Icons.folder_open_rounded,
                  isExpanded: true,
                  children: [
                    AppTreeNode<String>(
                      label: 'components (54 widgets)',
                      value: 'components_folder',
                      icon: Icons.folder_rounded,
                      isExpanded: true,
                      children: [
                        AppTreeNode<String>(label: 'foundations (8)', value: 'foundations_pkg', icon: Icons.grid_view_rounded),
                        AppTreeNode<String>(label: 'atoms (8)', value: 'atoms_pkg', icon: Icons.smart_button_rounded),
                        AppTreeNode<String>(label: 'forms (10)', value: 'forms_pkg', icon: Icons.edit_note_rounded),
                        AppTreeNode<String>(label: 'navigation (7)', value: 'nav_pkg', icon: Icons.navigation_rounded),
                        AppTreeNode<String>(label: 'feedback (8)', value: 'feedback_pkg', icon: Icons.notifications_active_rounded),
                        AppTreeNode<String>(label: 'surfaces (7)', value: 'surfaces_pkg', icon: Icons.layers_rounded),
                        AppTreeNode<String>(label: 'data_display (6)', value: 'data_pkg', icon: Icons.table_chart_rounded),
                      ],
                    ),
                    AppTreeNode<String>(label: 'tokens', value: 'tokens_pkg', icon: Icons.token_rounded),
                    AppTreeNode<String>(label: 'theme', value: 'theme_pkg', icon: Icons.palette_rounded),
                  ],
                ),
              ],
            ),
          ),
        ),

        // 5. AppTooltip
        const ComponentPreviewCard(
          title: 'AppTooltip',
          badgeText: 'Contextual Tooltip',
          description: 'Themed popup tooltip providing auxiliary context on mouse hover, tap, or long-press.',
          codeSnippet: ComponentSnippets.appTooltip,
          child: Wrap(
            spacing: AppSpacing.lg,
            children: [
              AppTooltip(
                message: 'Evicts expired cache entries older than 30s',
                triggerMode: TooltipTriggerMode.tap,
                child: Chip(
                  avatar: Icon(Icons.info_outline, size: 16),
                  label: Text('Tap For Cache Info'),
                ),
              ),
              AppTooltip(
                message: 'Encrypted via SQLCipher AES-256',
                triggerMode: TooltipTriggerMode.tap,
                child: Chip(
                  avatar: Icon(Icons.lock_outline, size: 16),
                  label: Text('Tap For Security Info'),
                ),
              ),
            ],
          ),
        ),

        // 6. AppVirtualList
        ComponentPreviewCard(
          title: 'AppVirtualList',
          badgeText: 'Virtualized List',
          description: 'High-performance lazy-loading builder list capable of smoothly handling thousands of items.',
          codeSnippet: ComponentSnippets.appVirtualList,
          child: Container(
            height: 160,
            decoration: BoxDecoration(
              borderRadius: AppRadius.radiusMd,
              border: Border.all(color: theme.cardBorder),
            ),
            child: AppVirtualList<int>(
              items: List.generate(20, (i) => i + 1),
              separatorBuilder: (_, __) => Divider(height: 1, color: theme.cardBorder),
              itemBuilder: (ctx, item, index) {
                return ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 12,
                    backgroundColor: theme.primary.withValues(alpha: 0.1),
                    child: Text('$item', style: TextStyle(fontSize: 10, color: theme.primary, fontWeight: FontWeight.bold)),
                  ),
                  title: Text('Virtualized Entity Item #$item', style: AppTypography.bodySmall.copyWith(color: theme.text)),
                  trailing: Icon(Icons.chevron_right, size: 16, color: theme.subtleText),
                  onTap: () => setState(() => _lastDataEvent = 'Virtual List Item #$item tapped'),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCarouselSlide(String title, String description, Color accent) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleMedium.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.gray700,
            ),
          ),
        ],
      ),
    );
  }
}
