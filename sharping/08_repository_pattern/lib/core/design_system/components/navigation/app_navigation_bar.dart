import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.label,
    this.activeIcon,
  });

  final IconData icon;
  final String label;
  final IconData? activeIcon;
}

class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.backgroundColor,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final bg = backgroundColor ?? appTheme.surface;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          top: BorderSide(color: appTheme.cardBorder, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: List.generate(items.length, (i) {
              final item = items[i];
              final selected = i == currentIndex;
              final iconData = selected ? (item.activeIcon ?? item.icon) : item.icon;

              return Expanded(
                child: Semantics(
                  selected: selected,
                  label: item.label,
                  button: true,
                  child: InkWell(
                    onTap: () {
                      AppHaptics.selection();
                      onTap(i);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          iconData,
                          size: 24,
                          color: selected ? appTheme.primary : appTheme.subtleText,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          item.label,
                          style: AppTypography.bodySmall.copyWith(
                            color: selected ? appTheme.primary : appTheme.subtleText,
                            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                            fontSize: 10,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
