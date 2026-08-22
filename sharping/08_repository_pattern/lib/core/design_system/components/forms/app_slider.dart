import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppSlider extends StatelessWidget {
  const AppSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0.0,
    this.max = 100.0,
    this.divisions,
    this.label,
    this.showValue = true,
    this.enabled = true,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final String? label;
  final bool showValue;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null || showValue)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (label != null)
                Text(
                  label!,
                  style: AppTypography.bodyMedium.copyWith(
                    color: appTheme.text,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              if (showValue)
                Text(
                  value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1),
                  style: AppTypography.bodySmall.copyWith(
                    color: appTheme.subtleText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        if (label != null || showValue) const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Text(
              min.toStringAsFixed(min.truncateToDouble() == min ? 0 : 1),
              style: AppTypography.bodySmall.copyWith(color: appTheme.subtleText),
            ),
            Expanded(
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                divisions: divisions,
                onChanged: enabled
                    ? (v) {
                        AppHaptics.light();
                        onChanged?.call(v);
                      }
                    : null,
                activeColor: enabled ? appTheme.primary : appTheme.disabled,
                inactiveColor: appTheme.inputBorder,
              ),
            ),
            Text(
              max.toStringAsFixed(max.truncateToDouble() == max ? 0 : 1),
              style: AppTypography.bodySmall.copyWith(color: appTheme.subtleText),
            ),
          ],
        ),
      ],
    );
  }
}
