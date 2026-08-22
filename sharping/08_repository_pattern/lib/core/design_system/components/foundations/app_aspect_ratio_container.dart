import 'package:flutter/material.dart';

/// A container widget that constrains its child to a given aspect ratio,
/// with support for min/max width/height clamping, alignment, and optional rounded clipping.
class AppAspectRatioContainer extends StatelessWidget {
  /// Creates a container with a custom aspect ratio.
  const AppAspectRatioContainer({
    super.key,
    required this.aspectRatio,
    required this.child,
    this.maxWidth,
    this.maxHeight,
    this.minWidth,
    this.minHeight,
    this.alignment = Alignment.center,
    this.clipBehavior = Clip.none,
    this.borderRadius,
  });

  /// Creates a square (1:1) aspect ratio container.
  const AppAspectRatioContainer.square({
    super.key,
    required this.child,
    this.maxWidth,
    this.maxHeight,
    this.minWidth,
    this.minHeight,
    this.alignment = Alignment.center,
    this.clipBehavior = Clip.none,
    this.borderRadius,
  }) : aspectRatio = 1.0;

  /// Creates a standard widescreen video (16:9) aspect ratio container.
  const AppAspectRatioContainer.video({
    super.key,
    required this.child,
    this.maxWidth,
    this.maxHeight,
    this.minWidth,
    this.minHeight,
    this.alignment = Alignment.center,
    this.clipBehavior = Clip.none,
    this.borderRadius,
  }) : aspectRatio = 16.0 / 9.0;

  /// Creates a standard photo (4:3) aspect ratio container.
  const AppAspectRatioContainer.photo({
    super.key,
    required this.child,
    this.maxWidth,
    this.maxHeight,
    this.minWidth,
    this.minHeight,
    this.alignment = Alignment.center,
    this.clipBehavior = Clip.none,
    this.borderRadius,
  }) : aspectRatio = 4.0 / 3.0;

  /// Creates a vertical portrait (9:16) aspect ratio container (e.g. stories / reels).
  const AppAspectRatioContainer.portrait({
    super.key,
    required this.child,
    this.maxWidth,
    this.maxHeight,
    this.minWidth,
    this.minHeight,
    this.alignment = Alignment.center,
    this.clipBehavior = Clip.none,
    this.borderRadius,
  }) : aspectRatio = 9.0 / 16.0;

  /// The aspect ratio to attempt to use.
  final double aspectRatio;

  /// The widget below this widget in the tree.
  final Widget child;

  /// Optional maximum width constraint.
  final double? maxWidth;

  /// Optional maximum height constraint.
  final double? maxHeight;

  /// Optional minimum width constraint.
  final double? minWidth;

  /// Optional minimum height constraint.
  final double? minHeight;

  /// How to align the aspect ratio container within its parent. Defaults to [Alignment.center].
  final AlignmentGeometry alignment;

  /// The clip behavior when [borderRadius] is provided or when clipping is enabled. Defaults to [Clip.none].
  final Clip clipBehavior;

  /// Optional border radius for rounded clipping.
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    Widget content = AspectRatio(
      aspectRatio: aspectRatio <= 0 ? 1.0 : aspectRatio,
      child: child,
    );

    if (borderRadius != null || clipBehavior != Clip.none) {
      content = ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.zero,
        clipBehavior: clipBehavior,
        child: content,
      );
    }

    if (minWidth != null || maxWidth != null || minHeight != null || maxHeight != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: minWidth ?? 0.0,
          maxWidth: maxWidth ?? double.infinity,
          minHeight: minHeight ?? 0.0,
          maxHeight: maxHeight ?? double.infinity,
        ),
        child: content,
      );
    }

    return Align(
      alignment: alignment,
      child: content,
    );
  }
}
