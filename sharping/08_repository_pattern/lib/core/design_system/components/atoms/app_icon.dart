import 'package:flutter/material.dart';
import '../../theme/app_theme_extension.dart';

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = 24.0,
    this.color,
    this.semanticsLabel,
  });

  final IconData icon;
  final double size;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? context.appTheme.text;

    if (semanticsLabel == null) {
      return ExcludeSemantics(
        child: Icon(icon, size: size, color: effectiveColor),
      );
    }

    return Semantics(
      label: semanticsLabel,
      image: true,
      child: Icon(icon, size: size, color: effectiveColor),
    );
  }
}
