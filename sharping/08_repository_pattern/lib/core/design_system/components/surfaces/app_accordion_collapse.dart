import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_curves.dart';
import '../../tokens/app_durations.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppAccordionCollapse extends StatefulWidget {
  const AppAccordionCollapse({
    super.key,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onExpansionChanged,
  });

  final String title;
  final Widget child;
  final bool initiallyExpanded;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final ValueChanged<bool>? onExpansionChanged;

  @override
  State<AppAccordionCollapse> createState() => _AppAccordionCollapseState();
}

class _AppAccordionCollapseState extends State<AppAccordionCollapse>
    with SingleTickerProviderStateMixin {
  late bool _expanded;
  late AnimationController _controller;
  late Animation<double> _heightFactor;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.normal,
      value: _expanded ? 1.0 : 0.0,
    );
    _heightFactor = _controller.drive(CurveTween(curve: AppCurves.emphasized));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    AppHaptics.selection();
    setState(() => _expanded = !_expanded);
    if (_expanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    widget.onExpansionChanged?.call(_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: appTheme.cardBackground,
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: appTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            expanded: _expanded,
            label: widget.title,
            child: InkWell(
              onTap: _toggle,
              borderRadius: _expanded
                  ? const BorderRadius.vertical(top: Radius.circular(AppRadius.md))
                  : AppRadius.radiusMd,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    if (widget.leading != null) ...[
                      widget.leading!,
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: AppTypography.bodyMedium.copyWith(
                              color: appTheme.text,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (widget.subtitle != null)
                            Text(
                              widget.subtitle!,
                              style: AppTypography.bodySmall.copyWith(
                                color: appTheme.subtleText,
                              ),
                            ),
                        ],
                      ),
                    ),
                    widget.trailing ??
                        AnimatedRotation(
                          turns: _expanded ? 0.5 : 0.0,
                          duration: AppDurations.normal,
                          curve: AppCurves.emphasized,
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            color: appTheme.subtleText,
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
          ClipRect(
            child: AnimatedBuilder(
              animation: _heightFactor,
              builder: (_, child) => Align(
                heightFactor: _heightFactor.value,
                child: child,
              ),
              child: Column(
                children: [
                  Divider(height: 1, color: appTheme.cardBorder),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: widget.child,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
