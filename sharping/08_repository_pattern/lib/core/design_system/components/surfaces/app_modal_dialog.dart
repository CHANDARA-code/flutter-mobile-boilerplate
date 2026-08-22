import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_curves.dart';
import '../../tokens/app_durations.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppModalDialog extends StatelessWidget {
  const AppModalDialog({
    super.key,
    required this.title,
    required this.content,
    this.actions,
    this.onClose,
    this.showCloseButton = true,
    this.maxWidth = 480.0,
  });

  final String title;
  final Widget content;
  final List<Widget>? actions;
  final VoidCallback? onClose;
  final bool showCloseButton;
  final double maxWidth;

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget content,
    List<Widget>? actions,
    bool barrierDismissible = true,
    double maxWidth = 480.0,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionDuration: AppDurations.normal,
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curvedValue = AppCurves.emphasized.transform(animation.value);
        return Transform.scale(
          scale: 0.9 + (0.1 * curvedValue),
          child: Opacity(
            opacity: animation.value,
            child: child,
          ),
        );
      },
      pageBuilder: (_, __, ___) => AppModalDialog(
        title: title,
        content: content,
        actions: actions,
        onClose: barrierDismissible
            ? () {
                AppHaptics.light();
                Navigator.of(context).pop();
              }
            : null,
        maxWidth: maxWidth,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: appTheme.cardBackground,
            borderRadius: AppRadius.radiusLg,
            border: Border.all(color: appTheme.cardBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl, AppSpacing.lg, AppSpacing.md, AppSpacing.lg,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppTypography.titleMedium.copyWith(
                          color: appTheme.text,
                        ),
                      ),
                    ),
                    if (showCloseButton)
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        color: appTheme.subtleText,
                        onPressed: () {
                          AppHaptics.light();
                          if (onClose != null) {
                            onClose!();
                          } else {
                            Navigator.of(context).pop();
                          }
                        },
                        tooltip: 'Close',
                      ),
                  ],
                ),
              ),
              Divider(height: 1, color: appTheme.cardBorder),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: content,
                ),
              ),
              if (actions != null && actions!.isNotEmpty) ...[
                Divider(height: 1, color: appTheme.cardBorder),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: actions!
                        .map((a) => Padding(
                              padding: const EdgeInsets.only(left: AppSpacing.sm),
                              child: a,
                            ),)
                        .toList(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
