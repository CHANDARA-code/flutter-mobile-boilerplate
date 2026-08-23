import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_curves.dart';
import '../../tokens/app_durations.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppSegment {
  const AppSegment({required this.label, this.icon});

  final String label;
  final Widget? icon;
}

class AppSegmentedControl extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selectedIndex,
    required this.onChanged,
    this.height = 36.0,
  });

  final List<AppSegment> segments;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: appTheme.inputBackground,
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: appTheme.inputBorder),
      ),
      child: Row(
        children: List.generate(segments.length, (i) {
          final seg = segments[i];
          final isSelected = i == selectedIndex;

          return Expanded(
            child: Semantics(
              selected: isSelected,
              label: seg.label,
              button: true,
              child: GestureDetector(
                onTap: () {
                  AppHaptics.selection();
                  onChanged(i);
                },
                child: AnimatedContainer(
                  duration: AppDurations.fast,
                  curve: AppCurves.standard,
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSelected ? appTheme.primary : Colors.transparent,
                    borderRadius: AppRadius.radiusSm,
                  ),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (seg.icon != null) ...[
                          IconTheme(
                            data: IconThemeData(
                              color: isSelected ? AppColors.white : appTheme.subtleText,
                              size: 14,
                            ),
                            child: seg.icon!,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                        Flexible(
                          child: Text(
                            seg.label,
                            style: AppTypography.bodySmall.copyWith(
                              color: isSelected ? AppColors.white : appTheme.subtleText,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
