import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppSearchInput extends StatefulWidget {
  const AppSearchInput({
    super.key,
    this.onSearch,
    this.onChanged,
    this.hint = 'Search...',
    this.controller,
    this.showClearButton = true,
    this.autofocus = false,
    this.enabled = true,
  });

  final ValueChanged<String>? onSearch;
  final ValueChanged<String>? onChanged;
  final String hint;
  final TextEditingController? controller;
  final bool showClearButton;
  final bool autofocus;
  final bool enabled;

  @override
  State<AppSearchInput> createState() => _AppSearchInputState();
}

class _AppSearchInputState extends State<AppSearchInput> {
  late final TextEditingController _controller;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _hasText = _controller.text.isNotEmpty;
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final hasText = _controller.text.isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
    widget.onChanged?.call(_controller.text);
  }

  void _clear() {
    AppHaptics.light();
    _controller.clear();
    widget.onChanged?.call('');
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.removeListener(_onTextChanged);
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return Semantics(
      textField: true,
      label: 'Search',
      enabled: widget.enabled,
      child: TextField(
        controller: _controller,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        textInputAction: TextInputAction.search,
        onSubmitted: widget.onSearch,
        style: AppTypography.bodyMedium.copyWith(color: appTheme.text),
        decoration: InputDecoration(
          hintText: widget.hint,
          filled: true,
          fillColor: widget.enabled
              ? appTheme.inputBackground
              : appTheme.disabled.withValues(alpha: 0.1),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: appTheme.subtleText,
            size: 20,
          ),
          suffixIcon: (widget.showClearButton && _hasText)
              ? IconButton(
                  icon: Icon(Icons.close, size: 18, color: appTheme.subtleText),
                  onPressed: _clear,
                  tooltip: 'Clear search',
                )
              : null,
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
          disabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.radiusMd,
            borderSide: BorderSide(color: appTheme.disabled.withValues(alpha: 0.3)),
          ),
        ),
      ),
    );
  }
}
