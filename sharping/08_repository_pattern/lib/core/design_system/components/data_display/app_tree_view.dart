import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_curves.dart';
import '../../tokens/app_durations.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppTreeNode<T> {
  const AppTreeNode({
    required this.label,
    required this.value,
    this.children = const [],
    this.icon,
    this.isExpanded = false,
  });

  final String label;
  final T value;
  final List<AppTreeNode<T>> children;
  final IconData? icon;
  final bool isExpanded;

  AppTreeNode<T> copyWith({bool? isExpanded}) => AppTreeNode<T>(
        label: label,
        value: value,
        children: children,
        icon: icon,
        isExpanded: isExpanded ?? this.isExpanded,
      );

  bool get hasChildren => children.isNotEmpty;
}

class AppTreeView<T> extends StatefulWidget {
  const AppTreeView({
    super.key,
    required this.nodes,
    this.onNodeTap,
    this.selectedValue,
    this.indentWidth = 20.0,
  });

  final List<AppTreeNode<T>> nodes;
  final ValueChanged<AppTreeNode<T>>? onNodeTap;
  final T? selectedValue;
  final double indentWidth;

  @override
  State<AppTreeView<T>> createState() => _AppTreeViewState<T>();
}

class _AppTreeViewState<T> extends State<AppTreeView<T>> {
  final Set<T> _expandedValues = <T>{};

  @override
  void initState() {
    super.initState();
    _collectInitialExpanded(widget.nodes);
  }

  @override
  void didUpdateWidget(covariant AppTreeView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.nodes != oldWidget.nodes) {
      _collectInitialExpanded(widget.nodes);
    }
  }

  void _collectInitialExpanded(List<AppTreeNode<T>> nodes) {
    for (final node in nodes) {
      if (node.isExpanded) {
        _expandedValues.add(node.value);
      }
      if (node.hasChildren) {
        _collectInitialExpanded(node.children);
      }
    }
  }

  void _toggleNode(AppTreeNode<T> node) {
    setState(() {
      if (_expandedValues.contains(node.value)) {
        _expandedValues.remove(node.value);
      } else {
        _expandedValues.add(node.value);
      }
    });
  }

  bool _isExpanded(AppTreeNode<T> node) => _expandedValues.contains(node.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _buildNodes(widget.nodes, 0),
    );
  }

  List<Widget> _buildNodes(List<AppTreeNode<T>> nodes, int depth) {
    final appTheme = context.appTheme;
    final widgets = <Widget>[];

    for (final node in nodes) {
      final isSelected = node.value == widget.selectedValue;
      final isExpanded = _isExpanded(node);

      widgets.add(
        Semantics(
          selected: isSelected,
          expanded: isExpanded,
          label: node.label,
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              AppHaptics.selection();
              if (node.hasChildren) {
                _toggleNode(node);
              }
              widget.onNodeTap?.call(
                node.isExpanded == isExpanded
                    ? node
                    : node.copyWith(isExpanded: isExpanded),
              );
            },
            child: Container(
              padding: EdgeInsets.only(
                left: AppSpacing.md + depth * widget.indentWidth,
                right: AppSpacing.md,
                top: AppSpacing.sm,
                bottom: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? appTheme.primary.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: AppRadius.radiusSm,
              ),
              child: Row(
                children: [
                  if (node.hasChildren)
                    AnimatedRotation(
                      turns: isExpanded ? 0.25 : 0.0,
                      duration: AppDurations.fast,
                      curve: AppCurves.emphasized,
                      child: Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: appTheme.subtleText,
                      ),
                    )
                  else
                    const SizedBox(width: 16),
                  const SizedBox(width: AppSpacing.xs),
                  if (node.icon != null)
                    Icon(
                      node.icon,
                      size: 16,
                      color: isSelected ? appTheme.primary : appTheme.subtleText,
                    ),
                  if (node.icon != null) const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      node.label,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMedium.copyWith(
                        color: isSelected ? appTheme.primary : appTheme.text,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      if (node.hasChildren && isExpanded) {
        widgets.addAll(_buildNodes(node.children, depth + 1));
      }
    }

    return widgets;
  }
}
