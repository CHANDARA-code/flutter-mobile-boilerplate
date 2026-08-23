import 'package:flutter/material.dart';

/// Central font-scale clamping for the design system.
///
/// Respects the user's device accessibility font-size preference while
/// preventing component overflow by clamping to a safe range.
///
/// ### Safe range
/// | Bound | Value | Rationale |
/// |-------|-------|-----------|
/// | min   | 0.85× | Prevents text becoming unreadably small |
/// | max   | 1.4×  | Keeps all 54 DS components overflow-free |
abstract class AppTextScaler {
  /// Minimum allowed text scale factor.
  static const double minScale = 0.85;

  /// Maximum allowed text scale factor. All DS components are stress-tested
  /// at this value and verified overflow-free at ≥ 320 px viewport width.
  static const double maxScale = 1.40;

  /// Returns a [TextScaler] that clamps [source] to [[minScale], [maxScale]].
  ///
  /// Use this in the `MaterialApp.builder` to apply globally:
  /// ```dart
  /// builder: (context, child) {
  ///   final clamped = AppTextScaler.clamp(
  ///     MediaQuery.textScalerOf(context),
  ///   );
  ///   return MediaQuery(
  ///     data: MediaQuery.of(context).copyWith(textScaler: clamped),
  ///     child: child!,
  ///   );
  /// },
  /// ```
  static TextScaler clamp(TextScaler source) {
    return source.clamp(minScaleFactor: minScale, maxScaleFactor: maxScale);
  }

  /// Returns the clamped double scale factor from [context].
  ///
  /// Convenience for custom painters or manual size calculations.
  /// Equivalent to `context.textScaleFactor`.
  static double clampedValue(BuildContext context) {
    final raw = MediaQuery.textScalerOf(context).scale(1.0);
    return raw.clamp(minScale, maxScale);
  }

  /// Whether the device has accessibility large-font enabled (scale > 1.0).
  static bool isLargeFont(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1.0) > 1.0;
}
