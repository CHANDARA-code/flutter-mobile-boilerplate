import 'dart:ui';
import 'package:flutter/material.dart';

/// A composited stack widget with support for backdrop blur ([BackdropFilter]),
/// tinted overlay color scrims, borders, and rounded corners.
class AppStackBox extends StatelessWidget {
  /// Creates a composited stack box.
  const AppStackBox({
    super.key,
    required this.children,
    this.alignment = AlignmentDirectional.topStart,
    this.fit = StackFit.loose,
    this.clipBehavior = Clip.hardEdge,
    this.blurRadius,
    this.overlayColor,
    this.borderRadius,
    this.border,
    this.width,
    this.height,
  });

  /// Creates a stack box with a background widget and an overlay widget on top.
  factory AppStackBox.overlay({
    Key? key,
    required Widget background,
    required Widget overlay,
    AlignmentGeometry alignment = Alignment.center,
    double? blurRadius,
    Color? overlayColor,
    BorderRadius? borderRadius,
    BoxBorder? border,
    Clip clipBehavior = Clip.hardEdge,
    double? width,
    double? height,
  }) {
    return AppStackBox(
      key: key,
      alignment: alignment,
      blurRadius: blurRadius,
      overlayColor: overlayColor,
      borderRadius: borderRadius,
      border: border,
      clipBehavior: clipBehavior,
      width: width,
      height: height,
      children: [background, overlay],
    );
  }

  /// Creates a frosted glass effect stack box with default blur.
  factory AppStackBox.glass({
    Key? key,
    required List<Widget> children,
    double blurRadius = 10.0,
    Color? overlayColor,
    BorderRadius? borderRadius,
    BoxBorder? border,
    AlignmentGeometry alignment = AlignmentDirectional.topStart,
    Clip clipBehavior = Clip.hardEdge,
    double? width,
    double? height,
  }) {
    return AppStackBox(
      key: key,
      alignment: alignment,
      blurRadius: blurRadius,
      overlayColor: overlayColor,
      borderRadius: borderRadius,
      border: border,
      clipBehavior: clipBehavior,
      width: width,
      height: height,
      children: children,
    );
  }

  /// The child widgets stacked on top of each other.
  final List<Widget> children;

  /// How to align the non-positioned and partially-positioned children in the stack.
  final AlignmentGeometry alignment;

  /// How to size the non-positioned children in the stack.
  final StackFit fit;

  /// The content will be clipped (or not) according to this option. Defaults to [Clip.hardEdge].
  final Clip clipBehavior;

  /// Optional blur radius for frosted glass backdrop effect.
  final double? blurRadius;

  /// Optional tinted overlay scrim color applied on top of the children.
  final Color? overlayColor;

  /// Optional border radius for container rounding.
  final BorderRadius? borderRadius;

  /// Optional border around the stack box.
  final BoxBorder? border;

  /// Optional explicit width constraint.
  final double? width;

  /// Optional explicit height constraint.
  final double? height;

  @override
  Widget build(BuildContext context) {
    Widget stack = Stack(
      alignment: alignment,
      fit: fit,
      clipBehavior: clipBehavior,
      children: [
        ...children,
        if (blurRadius != null && blurRadius! > 0)
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: blurRadius!,
                sigmaY: blurRadius!,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        if (overlayColor != null)
          Positioned.fill(
            child: ColoredBox(color: overlayColor!),
          ),
      ],
    );

    if (border != null || borderRadius != null) {
      stack = Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: border,
        ),
        clipBehavior: clipBehavior,
        child: stack,
      );
    } else if (width != null || height != null) {
      stack = SizedBox(
        width: width,
        height: height,
        child: stack,
      );
    }

    return stack;
  }
}
