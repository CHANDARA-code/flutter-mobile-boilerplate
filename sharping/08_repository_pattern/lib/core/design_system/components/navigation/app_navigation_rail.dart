import 'package:flutter/material.dart';
import '../../theme/app_theme_extension.dart';
import '../../tokens/app_haptics.dart';
import 'app_navigation_bar.dart';

class AppNavigationRail extends StatelessWidget {
  const AppNavigationRail({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.leading,
    this.trailing,
    this.extended = false,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget? leading;
  final Widget? trailing;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return NavigationRail(
      selectedIndex: selectedIndex,
      onDestinationSelected: (idx) {
        AppHaptics.selection();
        onDestinationSelected(idx);
      },
      extended: extended,
      leading: leading,
      trailing: trailing,
      backgroundColor: appTheme.surface,
      selectedIconTheme: IconThemeData(color: appTheme.primary),
      unselectedIconTheme: IconThemeData(color: appTheme.subtleText),
      selectedLabelTextStyle: TextStyle(color: appTheme.primary, fontWeight: FontWeight.w600),
      unselectedLabelTextStyle: TextStyle(color: appTheme.subtleText),
      destinations: items
          .map((item) => NavigationRailDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.activeIcon ?? item.icon),
                label: Text(item.label),
              ),)
          .toList(),
    );
  }
}
