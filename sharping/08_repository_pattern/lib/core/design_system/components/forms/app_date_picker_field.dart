import 'dart:async';
import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppDatePickerField extends StatefulWidget {
  const AppDatePickerField({
    super.key,
    this.selectedDate,
    required this.onDateSelected,
    this.label,
    this.hint = 'Select date',
    this.errorText,
    this.enabled = true,
    this.firstDate,
    this.lastDate,
  });

  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final String? label;
  final String hint;
  final String? errorText;
  final bool enabled;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  State<AppDatePickerField> createState() => _AppDatePickerFieldState();
}

class _AppDatePickerFieldState extends State<AppDatePickerField> {
  late final TextEditingController _displayController;

  @override
  void initState() {
    super.initState();
    _displayController = TextEditingController(
      text: widget.selectedDate != null ? _formatDate(widget.selectedDate!) : '',
    );
  }

  @override
  void didUpdateWidget(AppDatePickerField old) {
    super.didUpdateWidget(old);
    if (old.selectedDate != widget.selectedDate) {
      _displayController.text =
          widget.selectedDate != null ? _formatDate(widget.selectedDate!) : '';
    }
  }

  @override
  void dispose() {
    _displayController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate() async {
    if (!widget.enabled) return;
    unawaited(AppHaptics.light());
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.selectedDate ?? now,
      firstDate: widget.firstDate ?? DateTime(2000),
      lastDate: widget.lastDate ?? DateTime(2100),
    );
    if (picked != null) {
      widget.onDateSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return Semantics(
      textField: true,
      label: widget.label ?? 'Date picker',
      enabled: widget.enabled,
      child: GestureDetector(
        onTap: _pickDate,
        child: AbsorbPointer(
          child: TextField(
            controller: _displayController,
            readOnly: true,
            enabled: widget.enabled,
            style: AppTypography.bodyMedium.copyWith(color: appTheme.text),
            decoration: InputDecoration(
              labelText: widget.label,
              hintText: widget.hint,
              errorText: widget.errorText,
              filled: true,
              fillColor: widget.enabled
                  ? appTheme.inputBackground
                  : appTheme.disabled.withValues(alpha: 0.1),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              suffixIcon: Icon(
                Icons.calendar_today_outlined,
                size: 18,
                color: appTheme.subtleText,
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
          ),
        ),
      ),
    );
  }
}
