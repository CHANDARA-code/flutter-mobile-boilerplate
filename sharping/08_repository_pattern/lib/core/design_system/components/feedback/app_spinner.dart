import 'package:flutter/material.dart';
import '../../theme/app_theme_extension.dart';

enum AppSpinnerSize { sm, md, lg }

class AppSpinner extends StatelessWidget {
  const AppSpinner({
    super.key,
    this.size = AppSpinnerSize.md,
    this.color,
    this.strokeWidth = 2.5,
    this.semanticsLabel = 'Loading',
  });

  final AppSpinnerSize size;
  final Color? color;
  final double strokeWidth;
  final String semanticsLabel;

  double get _dimension {
    switch (size) {
      case AppSpinnerSize.sm:
        return 16.0;
      case AppSpinnerSize.md:
        return 32.0;
      case AppSpinnerSize.lg:
        return 48.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? context.appTheme.primary;
    return Semantics(
      label: semanticsLabel,
      child: SizedBox(
        width: _dimension,
        height: _dimension,
        child: CircularProgressIndicator(
          strokeWidth: strokeWidth,
          valueColor: AlwaysStoppedAnimation<Color>(effectiveColor),
        ),
      ),
    );
  }
}
