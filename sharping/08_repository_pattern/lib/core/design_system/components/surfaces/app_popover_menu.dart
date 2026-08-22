import 'package:flutter/material.dart';

import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppPopoverMenuItem {
  const AppPopoverMenuItem({
    required this.label,
    required this.onTap,
    this.icon,
    this.isDestructive = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool isDestructive;
  final bool enabled;
}

class AppPopoverMenu extends StatelessWidget {
  const AppPopoverMenu({
    super.key,
    required this.items,
    required this.child,
    this.tooltip,
    this.offset = Offset.zero,
  });

  final List<AppPopoverMenuItem> items;
  final Widget child;
  final String? tooltip;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      tooltip: tooltip ?? '',
      offset: offset,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
      itemBuilder: (_) => List.generate(items.length, (i) {
        final item = items[i];
        return PopupMenuItem<int>(
          value: i,
          enabled: item.enabled,
          child: Row(
            children: [
              if (item.icon != null) ...[
                Icon(
                  item.icon,
                  size: 18,
                  color: item.isDestructive
                      ? const Color(0xFFEF4444)
                      : null,
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(
                item.label,
                style: AppTypography.bodyMedium.copyWith(
                  color: item.isDestructive ? const Color(0xFFEF4444) : null,
                ),
              ),
            ],
          ),
        );
      }),
      onSelected: (i) => items[i].onTap(),
      child: child,
    );
  }
}
