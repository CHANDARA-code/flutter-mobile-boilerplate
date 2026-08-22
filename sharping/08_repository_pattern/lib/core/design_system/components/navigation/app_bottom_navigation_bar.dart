import 'package:flutter/material.dart';
import '../../theme/app_theme_extension.dart';
import '../../tokens/app_haptics.dart';
import 'app_navigation_bar.dart';

class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (idx) {
        AppHaptics.selection();
        onTap(idx);
      },
      selectedItemColor: appTheme.primary,
      unselectedItemColor: appTheme.subtleText,
      backgroundColor: appTheme.surface,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      items: items
          .map((item) => BottomNavigationBarItem(
                icon: Icon(item.icon),
                activeIcon: Icon(item.activeIcon ?? item.icon),
                label: item.label,
              ),)
          .toList(),
    );
  }
}
