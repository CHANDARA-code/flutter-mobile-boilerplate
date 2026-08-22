import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppDropdownItem<T> {
  const AppDropdownItem({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final Widget? icon;
}

class AppDropdownSelect<T> extends StatelessWidget {
  const AppDropdownSelect({
    super.key,
    required this.items,
    this.value,
    this.onChanged,
    this.label,
    this.hint,
    this.errorText,
    this.enabled = true,
  });

  final List<AppDropdownItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return Semantics(
      label: label,
      enabled: enabled,
      child: DropdownButtonFormField<T>(
        initialValue: value,
        onChanged: enabled
            ? (v) {
                AppHaptics.selection();
                onChanged?.call(v);
              }
            : null,
        style: AppTypography.bodyMedium.copyWith(color: appTheme.text),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          errorText: errorText,
          filled: true,
          fillColor: enabled
              ? appTheme.inputBackground
              : appTheme.disabled.withValues(alpha: 0.1),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          border: OutlineInputBorder(
            borderRadius: AppRadius.radiusMd,
            borderSide: BorderSide(color: appTheme.inputBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.radiusMd,
            borderSide: BorderSide(color: appTheme.inputBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: AppRadius.radiusMd,
            borderSide: BorderSide(color: appTheme.primary, width: 2.0),
          ),
          errorBorder: const OutlineInputBorder(
            borderRadius: AppRadius.radiusMd,
            borderSide: BorderSide(color: Color(0xFFEF4444)),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.radiusMd,
            borderSide: BorderSide(color: appTheme.disabled.withValues(alpha: 0.3)),
          ),
        ),
        items: items.map((item) {
          return DropdownMenuItem<T>(
            value: item.value,
            child: Row(
              children: [
                if (item.icon != null) ...[
                  IconTheme(
                    data: IconThemeData(color: appTheme.text, size: 18),
                    child: item.icon!,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Text(item.label),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
