import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/components/foundations/app_responsive_layout.dart';
import '../../core/design_system/theme/app_theme_extension.dart';
import '../view_models/showcase_view_model.dart';
import 'design_system_showcase/models/showcase_category.dart';
import 'design_system_showcase/models/viewport_mode.dart';
import 'design_system_showcase/sections/atoms_section.dart';
import 'design_system_showcase/sections/data_display_section.dart';
import 'design_system_showcase/sections/feedback_section.dart';
import 'design_system_showcase/sections/foundations_section.dart';
import 'design_system_showcase/sections/inputs_section.dart';
import 'design_system_showcase/sections/navigation_section.dart';
import 'design_system_showcase/sections/surfaces_section.dart';
import 'design_system_showcase/widgets/showcase_bottom_nav.dart';
import 'design_system_showcase/widgets/showcase_header.dart';
import 'design_system_showcase/widgets/showcase_navigation_rail.dart';
import 'design_system_showcase/widgets/viewport_simulator_frame.dart';

/// Interactive Enterprise Design System Showcase Screen for 54 components across 7 layers.
class DesignSystemShowcaseScreen extends StatelessWidget {

  const DesignSystemShowcaseScreen({super.key});
  static const String routeName = '/design-system-showcase';

  @override
  Widget build(BuildContext context) {
    // Check if ShowcaseViewModel is already provided in the ancestor tree, otherwise provide it
    Widget content;
    try {
      context.read<ShowcaseViewModel>();
      content = const _ShowcaseScaffold();
    } catch (_) {
      content = ChangeNotifierProvider<ShowcaseViewModel>(
        create: (_) => ShowcaseViewModel(),
        child: const _ShowcaseScaffold(),
      );
    }

    return content;
  }
}

class _ShowcaseScaffold extends StatelessWidget {
  const _ShowcaseScaffold();

  Widget _buildSection(ShowcaseCategory category) {
    switch (category) {
      case ShowcaseCategory.foundations:
        return const FoundationsSection();
      case ShowcaseCategory.atoms:
        return const AtomsSection();
      case ShowcaseCategory.inputs:
        return const InputsSection();
      case ShowcaseCategory.navigation:
        return const NavigationSection();
      case ShowcaseCategory.feedback:
        return const FeedbackSection();
      case ShowcaseCategory.surfaces:
        return const SurfacesSection();
      case ShowcaseCategory.dataDisplay:
        return const DataDisplaySection();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final showcaseVm = context.watch<ShowcaseViewModel>();

    final activeSection = _buildSection(showcaseVm.selectedCategory);
    final canvas = ViewportSimulatorFrame(
      mode: showcaseVm.viewportMode,
      onResetToResponsive: () => showcaseVm.setViewportMode(ViewportMode.responsive),
      child: activeSection,
    );

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            ShowcaseHeader(
              onBack: Navigator.of(context).canPop()
                  ? () => Navigator.of(context).pop()
                  : null,
            ),
            Expanded(
              child: AppResponsiveLayout(
                mobile: Column(
                  children: [
                    Expanded(child: canvas),
                    ShowcaseBottomNav(
                      selectedIndex: showcaseVm.selectedCategoryIndex,
                      onCategorySelected: showcaseVm.setCategoryIndex,
                    ),
                  ],
                ),
                tablet: Row(
                  children: [
                    ShowcaseNavigationRail(
                      selectedIndex: showcaseVm.selectedCategoryIndex,
                      onCategorySelected: showcaseVm.setCategoryIndex,
                      extended: false,
                    ),
                    VerticalDivider(width: 1, color: theme.cardBorder),
                    Expanded(child: canvas),
                  ],
                ),
                desktop: Row(
                  children: [
                    ShowcaseNavigationRail(
                      selectedIndex: showcaseVm.selectedCategoryIndex,
                      onCategorySelected: showcaseVm.setCategoryIndex,
                      extended: true,
                    ),
                    VerticalDivider(width: 1, color: theme.cardBorder),
                    Expanded(child: canvas),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
