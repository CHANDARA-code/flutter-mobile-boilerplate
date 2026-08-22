import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

enum AppChipVariant { filled, outlined, soft }

class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.variant = AppChipVariant.soft,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
    this.leadingIcon,
    this.color,
  });

  final String label;
  final AppChipVariant variant;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onDeleted;
  final Widget? leadingIcon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final accent = color ?? appTheme.primary;

    Color bg;
    Color fg;
    BorderSide border = BorderSide.none;

    switch (variant) {
      case AppChipVariant.filled:
        bg = selected ? accent : appTheme.cardBorder;
        fg = selected ? AppColors.white : appTheme.text;
        break;
      case AppChipVariant.outlined:
        bg = selected ? accent.withValues(alpha: 0.1) : Colors.transparent;
        fg = selected ? accent : appTheme.subtleText;
        border = BorderSide(color: selected ? accent : appTheme.inputBorder);
        break;
      case AppChipVariant.soft:
        bg = selected
            ? accent.withValues(alpha: 0.15)
            : appTheme.badgeBackground;
        fg = selected ? accent : appTheme.badgeText;
        break;
    }

    return Semantics(
      selected: selected,
      label: label,
      button: onSelected != null,
      child: GestureDetector(
        onTap: onSelected != null
            ? () {
                AppHaptics.selection();
                onSelected!(!selected);
              }
            : null,
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppRadius.radiusFull,
            border: border != BorderSide.none ? Border.fromBorderSide(border) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leadingIcon != null) ...[
                IconTheme(
                  data: IconThemeData(color: fg, size: 14),
                  child: leadingIcon!,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 12.0,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (onDeleted != null) ...[
                const SizedBox(width: AppSpacing.xs),
                GestureDetector(
                  onTap: () {
                    AppHaptics.light();
                    onDeleted!();
                  },
                  child: Icon(Icons.close, size: 14, color: fg),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
