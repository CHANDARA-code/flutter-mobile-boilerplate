import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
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
  late List<AppTreeNode<T>> _nodes;

  @override
  void initState() {
    super.initState();
    _nodes = List.from(widget.nodes);
  }

  void _toggleNode(int index, List<AppTreeNode<T>> nodes) {
    setState(() {
      nodes[index] = nodes[index].copyWith(isExpanded: !nodes[index].isExpanded);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _buildNodes(_nodes, 0),
    );
  }

  List<Widget> _buildNodes(List<AppTreeNode<T>> nodes, int depth) {
    final appTheme = context.appTheme;
    final widgets = <Widget>[];

    for (int i = 0; i < nodes.length; i++) {
      final node = nodes[i];
      final isSelected = node.value == widget.selectedValue;

      widgets.add(
        Semantics(
          selected: isSelected,
          expanded: node.isExpanded,
          label: node.label,
          button: true,
          child: GestureDetector(
            onTap: () {
              if (node.hasChildren) _toggleNode(i, nodes);
              widget.onNodeTap?.call(node);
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
                      turns: node.isExpanded ? 0.25 : 0.0,
                      duration: const Duration(milliseconds: 200),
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
                  Text(
                    node.label,
                    style: AppTypography.bodyMedium.copyWith(
                      color: isSelected ? appTheme.primary : appTheme.text,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      if (node.hasChildren && node.isExpanded) {
        widgets.addAll(_buildNodes(node.children, depth + 1));
      }
    }

    return widgets;
  }
}
