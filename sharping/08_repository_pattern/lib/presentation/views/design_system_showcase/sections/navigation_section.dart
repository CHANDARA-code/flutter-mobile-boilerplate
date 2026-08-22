import 'package:flutter/material.dart';
import '../../../../core/design_system/components/navigation/navigation.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../data/component_snippets.dart';
import '../widgets/component_preview_card.dart';

/// Layer 4 Showcase: Navigation controls and bars (7 components).
class NavigationSection extends StatefulWidget {
  const NavigationSection({super.key});

  @override
  State<NavigationSection> createState() => _NavigationSectionState();
}

class _NavigationSectionState extends State<NavigationSection>
    with SingleTickerProviderStateMixin {
  int _navBarIndex = 0;
  int _bottomNavIndex = 1;
  int _railIndex = 0;
  int _tabIndex = 0;
  int _segmentedIndex = 0;
  int _currentPage = 3;
  late TabController _tabController;

  final List<String> _breadcrumbItems = [
    'RepositoryApp',
    'Design System',
    'Navigation Layer',
    'Component Details',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() => _tabIndex = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    const navSampleItems = [
      AppNavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Feed'),
      AppNavItem(icon: Icons.search_outlined, activeIcon: Icons.search_rounded, label: 'Explore'),
      AppNavItem(icon: Icons.bookmark_outline, activeIcon: Icons.bookmark_rounded, label: 'Saved'),
      AppNavItem(icon: Icons.person_outline, activeIcon: Icons.person_rounded, label: 'Profile'),
    ];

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
                'Layer 4: Navigation',
                style: AppTypography.titleLarge.copyWith(
                  color: theme.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '7 navigation primitives: custom top bars, bottom bars, side rails, tab bars, breadcrumbs, multi-page paginators, and segmented sliders.',
                style: AppTypography.bodyMedium.copyWith(color: theme.subtleText),
              ),
            ],
          ),
        ),

        // 1. AppSegmentedControl
        ComponentPreviewCard(
          title: 'AppSegmentedControl',
          badgeText: 'Pill Switcher',
          description: 'Animated sliding pill segmented control with icons and text labels.',
          codeSnippet: ComponentSnippets.appSegmentedControl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSegmentedControl(
                selectedIndex: _segmentedIndex,
                onChanged: (idx) => setState(() => _segmentedIndex = idx),
                segments: const [
                  AppSegment(label: 'Day View', icon: Icon(Icons.calendar_view_day)),
                  AppSegment(label: 'Week View', icon: Icon(Icons.calendar_view_week)),
                  AppSegment(label: 'Month View', icon: Icon(Icons.calendar_month)),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Selected Segment: index #$_segmentedIndex',
                style: AppTypography.bodySmall.copyWith(color: theme.subtleText),
              ),
            ],
          ),
        ),

        // 2. AppTabs
        ComponentPreviewCard(
          title: 'AppTabs',
          badgeText: 'Tab Bar',
          description: 'Themed TabBar with active indicator underline, icon and text support, and controller integration.',
          codeSnippet: ComponentSnippets.appTabs,
          child: Column(
            children: [
              AppTabs(
                controller: _tabController,
                tabs: const [
                  AppTab(label: 'Overview', icon: Icon(Icons.dashboard_outlined, size: 16)),
                  AppTab(label: 'Telemetry', icon: Icon(Icons.analytics_outlined, size: 16)),
                  AppTab(label: 'Settings', icon: Icon(Icons.settings_outlined, size: 16)),
                ],
                onTap: (idx) => setState(() => _tabIndex = idx),
              ),
              Container(
                height: 70,
                margin: const EdgeInsets.only(top: AppSpacing.md),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.inputBackground,
                  borderRadius: AppRadius.radiusMd,
                  border: Border.all(color: theme.inputBorder),
                ),
                child: Text(
                  'Active Tab Content: Tab #$_tabIndex',
                  style: AppTypography.titleMedium.copyWith(
                    color: theme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        // 3. AppBreadcrumb
        ComponentPreviewCard(
          title: 'AppBreadcrumb',
          badgeText: 'Path Trail',
          description: 'Horizontal scrollable navigation trail with chevron dividers and interactive link nodes.',
          codeSnippet: ComponentSnippets.appBreadcrumb,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppBreadcrumb(
                items: List.generate(_breadcrumbItems.length, (i) {
                  final label = _breadcrumbItems[i];
                  final isLast = i == _breadcrumbItems.length - 1;
                  return AppBreadcrumbItem(
                    label: label,
                    onTap: isLast
                        ? null
                        : () {
                            setState(() {
                              _breadcrumbItems.removeRange(i + 1, _breadcrumbItems.length);
                            });
                          },
                  );
                }),
              ),
              if (_breadcrumbItems.length < 4) ...[
                const SizedBox(height: AppSpacing.sm),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      if (_breadcrumbItems.length == 1) {
                        _breadcrumbItems.add('Design System');
                      } else if (_breadcrumbItems.length == 2) {
                        _breadcrumbItems.add('Navigation Layer');
                      } else if (_breadcrumbItems.length == 3) {
                        _breadcrumbItems.add('Component Details');
                      }
                    });
                  },
                  icon: const Icon(Icons.add, size: 14),
                  label: const Text('Restore Trail Node'),
                ),
              ],
            ],
          ),
        ),

        // 4. AppPagination
        ComponentPreviewCard(
          title: 'AppPagination',
          badgeText: 'Multi-Page',
          description: 'Numerical page selector with first, previous, next, last, and ellipsis (...) jumps.',
          codeSnippet: ComponentSnippets.appPagination,
          child: Column(
            children: [
              AppPagination(
                currentPage: _currentPage,
                totalPages: 10,
                onPageChanged: (p) => setState(() => _currentPage = p),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Showing items on Page $_currentPage of 10',
                style: AppTypography.bodySmall.copyWith(color: theme.subtleText),
              ),
            ],
          ),
        ),

        // 5. AppNavigationBar
        ComponentPreviewCard(
          title: 'AppNavigationBar',
          badgeText: 'Custom App Bar',
          description: 'Custom bottom navigation bar with active icons, theme styling, and safe area wrapping.',
          codeSnippet: ComponentSnippets.appNavigationBar,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: AppRadius.radiusMd,
              border: Border.all(color: theme.cardBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: AppNavigationBar(
              currentIndex: _navBarIndex,
              items: navSampleItems,
              onTap: (idx) => setState(() => _navBarIndex = idx),
            ),
          ),
        ),

        // 6. AppBottomNavigationBar
        ComponentPreviewCard(
          title: 'AppBottomNavigationBar',
          badgeText: 'Material Bar',
          description: 'Standard Flutter BottomNavigationBar integration styled with design system tokens.',
          codeSnippet: ComponentSnippets.appBottomNavigationBar,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: AppRadius.radiusMd,
              border: Border.all(color: theme.cardBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: AppBottomNavigationBar(
              currentIndex: _bottomNavIndex,
              items: navSampleItems,
              onTap: (idx) => setState(() => _bottomNavIndex = idx),
            ),
          ),
        ),

        // 7. AppNavigationRail
        ComponentPreviewCard(
          title: 'AppNavigationRail',
          badgeText: 'Vertical Rail',
          description: 'Vertical sidebar navigation rail with compact vs extended labels, leading, and trailing widgets.',
          codeSnippet: ComponentSnippets.appNavigationRail,
          child: SizedBox(
            height: 200,
            child: Row(
              children: [
                AppNavigationRail(
                  selectedIndex: _railIndex,
                  onDestinationSelected: (idx) => setState(() => _railIndex = idx),
                  items: navSampleItems,
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: Center(
                    child: Text(
                      'Rail Selected Destination: #${_railIndex + 1} (${navSampleItems[_railIndex].label})',
                      style: AppTypography.bodyMedium.copyWith(color: theme.text),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
