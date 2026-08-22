import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.description,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;
  final String? description;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return Semantics(
      toggled: value,
      label: label,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled
            ? () {
                AppHaptics.selection();
                onChanged?.call(!value);
              }
            : null,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTypography.bodyMedium.copyWith(
                      color: enabled ? appTheme.text : appTheme.disabled,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      description!,
                      style: AppTypography.bodySmall.copyWith(
                        color: appTheme.subtleText,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: enabled
                  ? (v) {
                      AppHaptics.selection();
                      onChanged?.call(v);
                    }
                  : null,
              activeThumbColor: appTheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}
