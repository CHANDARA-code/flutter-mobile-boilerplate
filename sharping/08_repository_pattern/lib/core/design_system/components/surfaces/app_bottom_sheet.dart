import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_curves.dart';
import '../../tokens/app_durations.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.showDragHandle = true,
    this.showCloseButton = false,
    this.padding,
    this.maxHeightFraction = 0.9,
  });

  final Widget child;
  final String? title;
  final VoidCallback? onClose;
  final bool showDragHandle;
  final bool showCloseButton;
  final EdgeInsetsGeometry? padding;
  final double maxHeightFraction;

  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    String? title,
    bool isDismissible = true,
    bool showDragHandle = true,
    EdgeInsetsGeometry? padding,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isDismissible: isDismissible,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: const AnimationStyle(
        duration: AppDurations.normal,
        curve: AppCurves.emphasized,
        reverseDuration: AppDurations.normal,
        reverseCurve: AppCurves.emphasized,
      ),
      builder: (_) => AppBottomSheet(
        title: title,
        showDragHandle: showDragHandle,
        onClose: isDismissible
            ? () {
                AppHaptics.light();
                Navigator.of(context).pop();
              }
            : null,
        padding: padding,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.25,
      maxChildSize: maxHeightFraction,
      expand: false,
      builder: (_, scrollController) {
        return DecoratedBox(
          decoration: BoxDecoration(
            color: appTheme.cardBackground,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
            border: Border.all(color: appTheme.cardBorder),
          ),
          child: Column(
            children: [
              if (showDragHandle)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: appTheme.disabled,
                      borderRadius: AppRadius.radiusFull,
                    ),
                  ),
                ),
              if (title != null || showCloseButton)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title ?? '',
                          style: AppTypography.titleMedium.copyWith(
                            color: appTheme.text,
                          ),
                        ),
                      ),
                      if (showCloseButton)
                        IconButton(
                          icon: const Icon(Icons.close),
                          color: appTheme.subtleText,
                          onPressed: () {
                            AppHaptics.light();
                            if (onClose != null) {
                              onClose!();
                            } else {
                              Navigator.of(context).pop();
                            }
                          },
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: padding ?? const EdgeInsets.all(AppSpacing.xl),
                  child: child,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
