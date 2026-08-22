import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_radius.dart';

enum AppIconButtonVariant { filled, ghost, outline }

enum AppIconButtonSize { sm, md, lg }

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.variant = AppIconButtonVariant.ghost,
    this.size = AppIconButtonSize.md,
    this.tooltip,
    this.semanticsLabel,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;
  final AppIconButtonSize size;
  final String? tooltip;
  final String? semanticsLabel;

  double get _dimension {
    switch (size) {
      case AppIconButtonSize.sm:
        return 36.0;
      case AppIconButtonSize.md:
        return 44.0;
      case AppIconButtonSize.lg:
        return 52.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final bool disabled = onPressed == null;

    Color backgroundColor;
    Color foregroundColor;
    BorderSide borderSide = BorderSide.none;

    switch (variant) {
      case AppIconButtonVariant.filled:
        backgroundColor = disabled ? appTheme.disabled : appTheme.primary;
        foregroundColor = AppColors.white;
        break;
      case AppIconButtonVariant.ghost:
        backgroundColor = Colors.transparent;
        foregroundColor = disabled ? appTheme.disabled : appTheme.text;
        break;
      case AppIconButtonVariant.outline:
        backgroundColor = Colors.transparent;
        foregroundColor = disabled ? appTheme.disabled : appTheme.text;
        borderSide = BorderSide(
          color: disabled ? appTheme.disabled : appTheme.cardBorder,
        );
        break;
    }

    Widget button = Semantics(
      button: true,
      label: semanticsLabel ?? tooltip,
      enabled: !disabled,
      child: SizedBox(
        width: _dimension,
        height: _dimension,
        child: Material(
          color: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.radiusMd,
            side: borderSide,
          ),
          child: InkWell(
            onTap: disabled
                ? null
                : () {
                    AppHaptics.light();
                    onPressed!();
                  },
            borderRadius: AppRadius.radiusMd,
            child: Center(
              child: IconTheme(
                data: IconThemeData(color: foregroundColor, size: _dimension * 0.45),
                child: icon,
              ),
            ),
          ),
        ),
      ),
    );

    if (tooltip != null) {
      button = Tooltip(message: tooltip, child: button);
    }

    return button;
  }
}
