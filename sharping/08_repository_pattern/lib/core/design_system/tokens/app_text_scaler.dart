import 'package:flutter/material.dart';

/// Immutable utility class encapsulating font-scaling clamping rules and context helpers.
///
/// Ensures accessibility font scaling preferences are respected while preventing
/// UI breakages and layout overflows by bounding scale factors within [minScaleFactor] (0.85x)
/// and [maxScaleFactor] (1.40x).
abstract final class AppTextScaler {
  /// Minimum safe font scale factor (0.85x).
  static const double minScaleFactor = 0.85;

  /// Maximum safe font scale factor (1.40x).
  static const double maxScaleFactor = 1.40;

  /// Clamps the given [baseScaler] to ensure it scales within [[minScaleFactor], [maxScaleFactor]].
  static TextScaler clamp(TextScaler baseScaler) =>
      baseScaler.clamp(minScaleFactor: minScaleFactor, maxScaleFactor: maxScaleFactor);

  /// Clamps a raw numeric [scale] factor to [[minScaleFactor], [maxScaleFactor]].
  static double clampScale(double scale) =>
      scale.clamp(minScaleFactor, maxScaleFactor);

  /// Resolves and returns the ambient [TextScaler] scale factor for the given [context],
  /// clamped between [minScaleFactor] and [maxScaleFactor].
  static double scaleFactorOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1.0).clamp(minScaleFactor, maxScaleFactor);
}
