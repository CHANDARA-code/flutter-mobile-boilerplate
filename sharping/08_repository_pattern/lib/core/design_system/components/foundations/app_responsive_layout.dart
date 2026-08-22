import 'package:flutter/material.dart';
import '../../responsive/responsive_layout.dart';

/// Enum representing the target responsive device category.
enum AppDeviceType {
  mobile,
  tablet,
  desktop,
}

/// A responsive layout widget that renders different widget branches or a builder
/// based on screen width breakpoints defined by [AppBreakpoints].
///
/// Breakpoints:
/// - Mobile: < 768.0px
/// - Tablet: 768.0px - 1200.0px
/// - Desktop: >= 1200.0px
class AppResponsiveLayout extends StatelessWidget {
  /// Standard constructor providing explicit widget branches for each form factor.
  const AppResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  }) : builder = null;

  /// Builder constructor allowing dynamic layout calculations based on constraints and [AppDeviceType].
  const AppResponsiveLayout.builder({
    super.key,
    required Widget Function(BuildContext context, BoxConstraints constraints, AppDeviceType deviceType) this.builder,
  })  : mobile = const SizedBox.shrink(),
        tablet = null,
        desktop = null;

  /// Widget rendered when viewport width is in mobile range (< 768.0px),
  /// or when tablet/desktop widgets are not specified.
  final Widget mobile;

  /// Optional widget rendered when viewport width is in tablet range (768.0px - 1200.0px).
  /// Falls back to [mobile] if null.
  final Widget? tablet;

  /// Optional widget rendered when viewport width is in desktop range (>= 1200.0px).
  /// Falls back to [tablet] or [mobile] if null.
  final Widget? desktop;

  /// Optional builder function invoked when using [AppResponsiveLayout.builder].
  final Widget Function(BuildContext context, BoxConstraints constraints, AppDeviceType deviceType)? builder;

  /// Returns true if the screen width is less than [AppBreakpoints.mobileMax] (768.0px).
  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.mobileMax;

  /// Returns true if the screen width is between [AppBreakpoints.mobileMax] (768.0px)
  /// and [AppBreakpoints.tabletMax] (1200.0px).
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= AppBreakpoints.mobileMax && width < AppBreakpoints.tabletMax;
  }

  /// Returns true if the screen width is greater than or equal to [AppBreakpoints.tabletMax] (1200.0px).
  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= AppBreakpoints.tabletMax;

  /// Resolves the current [AppDeviceType] from the ambient [MediaQuery].
  static AppDeviceType deviceType(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= AppBreakpoints.tabletMax) return AppDeviceType.desktop;
    if (width >= AppBreakpoints.mobileMax) return AppDeviceType.tablet;
    return AppDeviceType.mobile;
  }

  /// Utility to resolve a value of type [T] based on the current responsive breakpoint.
  static T value<T>({
    required BuildContext context,
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= AppBreakpoints.tabletMax && desktop != null) {
      return desktop;
    }
    if (width >= AppBreakpoints.mobileMax && tablet != null) {
      return tablet;
    }
    return mobile;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final type = width >= AppBreakpoints.tabletMax
            ? AppDeviceType.desktop
            : width >= AppBreakpoints.mobileMax
                ? AppDeviceType.tablet
                : AppDeviceType.mobile;

        if (builder != null) {
          return builder!(context, constraints, type);
        }

        if (type == AppDeviceType.desktop && desktop != null) {
          return desktop!;
        }
        if ((type == AppDeviceType.desktop || type == AppDeviceType.tablet) && tablet != null) {
          return tablet!;
        }
        return mobile;
      },
    );
  }
}
