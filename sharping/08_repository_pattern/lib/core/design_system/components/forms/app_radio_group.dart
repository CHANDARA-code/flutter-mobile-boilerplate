import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppRadioOption<T> {
  const AppRadioOption({
    required this.value,
    required this.label,
    this.description,
  });

  final T value;
  final String label;
  final String? description;
}

class AppRadioGroup<T> extends StatelessWidget {
  const AppRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.onChanged,
    this.label,
    this.enabled = true,
    this.direction = Axis.vertical,
  });

  final List<AppRadioOption<T>> options;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final bool enabled;
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    final items = options.map((opt) {
      return Semantics(
        checked: groupValue == opt.value,
        label: opt.label,
        enabled: enabled,
        child: GestureDetector(
          onTap: enabled
              ? () {
                  AppHaptics.selection();
                  onChanged?.call(opt.value);
                }
              : null,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Radio<T>(
                  value: opt.value,
                  // ignore: deprecated_member_use
                  groupValue: groupValue,
                  // ignore: deprecated_member_use
                  onChanged: enabled
                      ? (v) {
                          AppHaptics.selection();
                          onChanged?.call(v);
                        }
                      : null,
                  activeColor: appTheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        opt.label,
                        style: AppTypography.bodyMedium.copyWith(
                          color: enabled ? appTheme.text : appTheme.disabled,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (opt.description != null)
                        Text(
                          opt.description!,
                          style: AppTypography.bodySmall.copyWith(
                            color: appTheme.subtleText,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();

    Widget list;
    if (direction == Axis.vertical) {
      list = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items
            .map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: item,
                ),)
            .toList(),
      );
    } else {
      list = Wrap(
        spacing: AppSpacing.lg,
        children: items,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTypography.bodyMedium.copyWith(
              color: appTheme.text,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        list,
      ],
    );
  }
}
