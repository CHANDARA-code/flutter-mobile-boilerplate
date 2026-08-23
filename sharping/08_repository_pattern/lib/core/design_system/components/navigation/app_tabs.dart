import 'package:flutter/material.dart';
import '../../theme/app_theme_extension.dart';
import '../../tokens/app_haptics.dart';

class AppTab {
  const AppTab({required this.label, this.icon});

  final String label;
  final Widget? icon;
}

class AppTabs extends StatelessWidget {
  const AppTabs({
    super.key,
    required this.tabs,
    this.controller,
    this.onTap,
    this.isScrollable = false,
  });

  final List<AppTab> tabs;
  final TabController? controller;
  final ValueChanged<int>? onTap;
  final bool isScrollable;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return TabBar(
      controller: controller,
      onTap: (idx) {
        AppHaptics.selection();
        onTap?.call(idx);
      },
      isScrollable: isScrollable,
      indicatorColor: appTheme.primary,
      labelColor: appTheme.primary,
      unselectedLabelColor: appTheme.subtleText,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: appTheme.cardBorder,
      tabs: tabs
          .map((t) => Tab(
                text: t.icon == null ? t.label : null,
                child: t.icon != null
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          t.icon!,
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              t.label,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      )
                    : null,
              ),)
          .toList(),
    );
  }
}
