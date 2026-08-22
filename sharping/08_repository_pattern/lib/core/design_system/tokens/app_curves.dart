import 'package:flutter/animation.dart';

abstract class AppCurves {
  /// Curves.easeInOutCubicEmphasized: Expressive, modern Material 3 emphasized motion.
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;

  /// Curves.easeOutCubic: Smooth entry transitions, drawers sliding into view, radar pulses.
  static const Curve decelerate = Curves.easeOutCubic;

  /// Curves.easeInOutCubic: Smooth bidirectional state transitions, progress bars, carousels.
  static const Curve standard = Curves.easeInOutCubic;

  /// Curves.elasticOut: Playful overshoot/spring physics for badge pops and micro-triggers.
  static const Curve spring = Curves.elasticOut;
}
