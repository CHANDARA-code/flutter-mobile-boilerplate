import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_curves.dart';
import '../../tokens/app_durations.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

enum AppDrawerAnchor { start, end }

class AppDrawerModal extends StatelessWidget {
  const AppDrawerModal({
    super.key,
    required this.child,
    this.title,
    this.width = 320.0,
    this.anchor = AppDrawerAnchor.start,
    this.showCloseButton = true,
    this.header,
    this.footer,
  });

  final Widget child;
  final String? title;
  final double width;
  final AppDrawerAnchor anchor;
  final bool showCloseButton;
  final Widget? header;
  final Widget? footer;

  static void show(
    BuildContext context, {
    required Widget child,
    String? title,
    double width = 320.0,
    AppDrawerAnchor anchor = AppDrawerAnchor.start,
    bool showCloseButton = true,
    Widget? header,
    Widget? footer,
  }) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss drawer',
      barrierColor: Colors.black54,
      transitionDuration: AppDurations.normal,
      pageBuilder: (ctx, _, __) => AppDrawerModal(
        title: title,
        width: width,
        anchor: anchor,
        showCloseButton: showCloseButton,
        header: header,
        footer: footer,
        child: child,
      ),
      transitionBuilder: (_, anim, __, child) {
        final dx = anchor == AppDrawerAnchor.start ? -1.0 : 1.0;

        return SlideTransition(
          position: Tween<Offset>(
            begin: Offset(dx, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: AppCurves.decelerate)),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final isStart = anchor == AppDrawerAnchor.start;

    return Align(
      alignment: isStart ? Alignment.centerLeft : Alignment.centerRight,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: width,
          height: double.infinity,
          decoration: BoxDecoration(
            color: appTheme.cardBackground,
            border: Border(
              right: isStart ? BorderSide(color: appTheme.cardBorder) : BorderSide.none,
              left: !isStart ? BorderSide(color: appTheme.cardBorder) : BorderSide.none,
            ),
          ),
          child: Column(
            children: [
              if (title != null || showCloseButton)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title ?? '',
                          style: AppTypography.titleMedium.copyWith(color: appTheme.text),
                        ),
                      ),
                      if (showCloseButton)
                        IconButton(
                          icon: const Icon(Icons.close),
                          color: appTheme.subtleText,
                          onPressed: () {
                            AppHaptics.light();
                            Navigator.of(context).pop();
                          },
                          tooltip: 'Close',
                        ),
                    ],
                  ),
                ),
              if (header != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: header,
                ),
              Divider(color: appTheme.cardBorder),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: child,
                ),
              ),
              if (footer != null) ...[
                Divider(color: appTheme.cardBorder),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: footer,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
