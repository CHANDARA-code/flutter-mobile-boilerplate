import 'package:flutter/animation.dart';

/// Centralized motion/animation tokens for the design system.
/// All component transitions should reference these rather than
/// hard-coded Duration/Curve values.
abstract class AppDurations {
  /// 150ms — micro-interactions: icon swaps, ripple, toggle flick
  static const Duration fast = Duration(milliseconds: 150);

  /// 250ms — standard transitions: accordion, chip select, badge update
  static const Duration normal = Duration(milliseconds: 250);

  /// 400ms — emphasis transitions: page slides, sheet reveal, drawer open
  static const Duration slow = Duration(milliseconds: 400);

  /// 600ms — staged loading: skeleton → content reveal
  static const Duration xslow = Duration(milliseconds: 600);
}

abstract class AppCurves {
  /// Standard ease-out: most enter animations and list inserts
  static const Curve decelerate = Curves.easeOutCubic;

  /// Standard ease-in: most exit animations and list removals
  static const Curve accelerate = Curves.easeInCubic;

  /// Material 3 emphasized easing for primary transitions (e.g. page entry)
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;

  /// Elastic spring feel for playful interactions (e.g. FAB, pull-to-refresh)
  static const Curve spring = Curves.elasticOut;

  /// Linear — use only for looping progress indicators
  static const Curve linear = Curves.linear;
}

/// Convenience bundle pairing a duration and a curve for a single animation.
class AppMotion {
  const AppMotion({required this.duration, required this.curve});

  final Duration duration;
  final Curve curve;

  /// Micro-interaction — icon swap, badge count change
  static const AppMotion micro =
      AppMotion(duration: AppDurations.fast, curve: AppCurves.decelerate);

  /// Standard UI transition — toggle, chip, accordion
  static const AppMotion standard =
      AppMotion(duration: AppDurations.normal, curve: AppCurves.emphasized);

  /// Expressive reveal — bottom sheet, modal dialog, drawer
  static const AppMotion reveal =
      AppMotion(duration: AppDurations.slow, curve: AppCurves.decelerate);

  /// Emphasis exit — sheet dismiss, dialog close
  static const AppMotion exit =
      AppMotion(duration: AppDurations.normal, curve: AppCurves.accelerate);

  /// Playful spring — pull-to-refresh, FAB press
  static const AppMotion spring =
      AppMotion(duration: AppDurations.slow, curve: AppCurves.spring);
}
