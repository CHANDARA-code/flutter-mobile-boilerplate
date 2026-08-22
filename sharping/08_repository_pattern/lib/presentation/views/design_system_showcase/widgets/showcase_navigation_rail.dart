import 'package:flutter/material.dart';
import '../../../../core/design_system/components/navigation/app_navigation_bar.dart';
import '../../../../core/design_system/components/navigation/app_navigation_rail.dart';
import '../models/showcase_category.dart';

/// Adaptive Navigation Rail for Tablet and Desktop viewports.
class ShowcaseNavigationRail extends StatelessWidget {

  const ShowcaseNavigationRail({
    super.key,
    required this.selectedIndex,
    required this.onCategorySelected,
    this.extended = false,
  });
  final int selectedIndex;
  final ValueChanged<int> onCategorySelected;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final navItems = ShowcaseCategory.values.map((cat) {
      return AppNavItem(
        icon: cat.icon,
        label: extended ? '${cat.label} (${cat.componentCount})' : cat.shortLabel,
      );
    }).toList();

    return AppNavigationRail(
      selectedIndex: selectedIndex,
      onDestinationSelected: onCategorySelected,
      extended: extended,
      items: navItems,
    );
  }
}
