import 'package:flutter/material.dart';
import 'flavor_config.dart';

/// A widget that overlays an environment banner in non-production builds.
class FlavorBanner extends StatelessWidget {
  final Widget child;
  final bool? overrideShow;
  final AppFlavor? overrideFlavor;
  final BannerLocation? overrideLocation;

  const FlavorBanner({
    super.key,
    required this.child,
    this.overrideShow,
    this.overrideFlavor,
    this.overrideLocation,
  });

  /// Factory helper for use in [MaterialApp.builder].
  static TransitionBuilder builder({
    bool? overrideShow,
    AppFlavor? overrideFlavor,
    BannerLocation? overrideLocation,
  }) {
    return (BuildContext context, Widget? child) {
      return FlavorBanner(
        overrideShow: overrideShow,
        overrideFlavor: overrideFlavor,
        overrideLocation: overrideLocation,
        child: child ?? const SizedBox.shrink(),
      );
    };
  }

  @override
  Widget build(BuildContext context) {
    final isConfigured = FlavorConfig.isInitialized;
    final show =
        overrideShow ?? (isConfigured ? FlavorConfig.instance.showBanner : false);

    if (!show) {
      return child;
    }

    final flavor =
        overrideFlavor ?? (isConfigured ? FlavorConfig.instance.flavor : AppFlavor.dev);
    final location = overrideLocation ??
        (isConfigured
            ? FlavorConfig.instance.bannerLocation
            : BannerLocation.topStart);

    final ambientDirection =
        Directionality.maybeOf(context) ?? TextDirection.ltr;

    return Directionality(
      textDirection: ambientDirection,
      child: Banner(
        message: flavor.bannerName,
        location: location,
        color: flavor.bannerColor,
        textStyle: TextStyle(
          color: flavor.bannerTextColor,
          fontSize: 10.0,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.0,
          height: 1.2,
        ),
        child: child,
      ),
    );
  }
}
