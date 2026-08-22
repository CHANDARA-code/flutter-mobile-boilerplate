import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../responsive/responsive_layout.dart';
import '../../tokens/app_spacing.dart';

/// A responsive multi-column grid layout widget that adapts column counts
/// based on responsive breakpoints or uses an explicit column count override.
class AppGrid extends StatelessWidget {
  /// Creates a responsive grid layout.
  const AppGrid({
    super.key,
    required this.children,
    this.crossAxisCount,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 4,
    this.spacing = AppSpacing.md,
    this.runSpacing = AppSpacing.md,
    this.childAspectRatio = 1.0,
    this.mainAxisExtent,
    this.shrinkWrap = false,
    this.physics,
    this.padding,
    this.controller,
  });

  /// The list of child widgets displayed inside the grid.
  final List<Widget> children;

  /// Explicit number of columns. If provided, overrides responsive column calculations.
  final int? crossAxisCount;

  /// Number of columns when viewport width < [AppBreakpoints.mobileMax] (768.0px). Defaults to 1.
  final int mobileColumns;

  /// Number of columns when viewport width is between 768.0px and 1200.0px. Defaults to 2.
  final int tabletColumns;

  /// Number of columns when viewport width >= [AppBreakpoints.tabletMax] (1200.0px). Defaults to 4.
  final int desktopColumns;

  /// Spacing between columns along the cross axis. Defaults to [AppSpacing.md] (12.0).
  final double spacing;

  /// Spacing between rows along the main axis. Defaults to [AppSpacing.md] (12.0).
  final double runSpacing;

  /// The ratio of cross-axis to main-axis extent of each child. Defaults to 1.0.
  final double childAspectRatio;

  /// The extent of each tile along the main axis. If provided, [childAspectRatio] is ignored.
  final double? mainAxisExtent;

  /// Whether the extent of the scroll view in the scroll direction should be determined
  /// by the contents. Defaults to false.
  final bool shrinkWrap;

  /// How the scroll view should respond to user input.
  final ScrollPhysics? physics;

  /// The amount of space by which to inset the children.
  final EdgeInsetsGeometry? padding;

  /// An object that can be used to control the position to which this scroll view is scrolled.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return shrinkWrap ? const SizedBox.shrink() : const SizedBox.expand();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final int columns;
        if (crossAxisCount != null) {
          columns = math.max(1, crossAxisCount!);
        } else {
          final width = constraints.maxWidth;
          if (width >= AppBreakpoints.tabletMax) {
            columns = math.max(1, desktopColumns);
          } else if (width >= AppBreakpoints.mobileMax) {
            columns = math.max(1, tabletColumns);
          } else {
            columns = math.max(1, mobileColumns);
          }
        }

        return GridView.builder(
          padding: padding,
          shrinkWrap: shrinkWrap,
          physics: physics,
          controller: controller,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: runSpacing,
            childAspectRatio: childAspectRatio,
            mainAxisExtent: mainAxisExtent,
          ),
          itemCount: children.length,
          itemBuilder: (context, index) => children[index],
        );
      },
    );
  }
}
