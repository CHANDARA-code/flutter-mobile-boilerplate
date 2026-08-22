import 'package:flutter/material.dart';

/// A wrapper widget around [SafeArea] supporting selective edge avoidance,
/// minimum insets, view padding maintenance, and optional background color containment.
class AppSafeAreaWrapper extends StatelessWidget {
  /// Default constructor with all edges enabled by default.
  const AppSafeAreaWrapper({
    super.key,
    required this.child,
    this.top = true,
    this.bottom = true,
    this.left = true,
    this.right = true,
    this.minimum = EdgeInsets.zero,
    this.maintainBottomViewPadding = false,
    this.backgroundColor,
  });

  /// Insets safe area only at the top edge (e.g. status bar / notch).
  const AppSafeAreaWrapper.topOnly({
    super.key,
    required this.child,
    this.minimum = EdgeInsets.zero,
    this.backgroundColor,
    this.maintainBottomViewPadding = false,
  })  : top = true,
        bottom = false,
        left = false,
        right = false;

  /// Insets safe area only at the bottom edge (e.g. home indicator).
  const AppSafeAreaWrapper.bottomOnly({
    super.key,
    required this.child,
    this.minimum = EdgeInsets.zero,
    this.backgroundColor,
    this.maintainBottomViewPadding = false,
  })  : top = false,
        bottom = true,
        left = false,
        right = false;

  /// Insets safe area only at left and right edges (e.g. landscape side cutouts).
  const AppSafeAreaWrapper.horizontalOnly({
    super.key,
    required this.child,
    this.minimum = EdgeInsets.zero,
    this.backgroundColor,
    this.maintainBottomViewPadding = false,
  })  : top = false,
        bottom = false,
        left = true,
        right = true;

  /// The child widget to be enclosed in the safe area.
  final Widget child;

  /// Whether to avoid system intrusions at the top.
  final bool top;

  /// Whether to avoid system intrusions at the bottom.
  final bool bottom;

  /// Whether to avoid system intrusions on the left.
  final bool left;

  /// Whether to avoid system intrusions on the right.
  final bool right;

  /// Minimum padding to apply even if system intrusions are zero.
  final EdgeInsets minimum;

  /// Specifies whether [SafeArea] should maintain bottom view padding.
  final bool maintainBottomViewPadding;

  /// Optional background color filled behind the safe area wrapper.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    Widget result = SafeArea(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      minimum: minimum,
      maintainBottomViewPadding: maintainBottomViewPadding,
      child: child,
    );

    if (backgroundColor != null) {
      result = ColoredBox(
        color: backgroundColor!,
        child: result,
      );
    }

    return result;
  }
}
