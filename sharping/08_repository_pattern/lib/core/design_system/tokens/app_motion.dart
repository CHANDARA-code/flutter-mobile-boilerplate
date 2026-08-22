import 'package:flutter/animation.dart';
import 'app_curves.dart';
import 'app_durations.dart';

export 'app_curves.dart';
export 'app_durations.dart';

abstract class AppMotion {
  static const Duration fast = AppDurations.fast;
  static const Duration normal = AppDurations.normal;
  static const Duration slow = AppDurations.slow;

  static const Curve emphasized = AppCurves.emphasized;
  static const Curve decelerate = AppCurves.decelerate;
  static const Curve standard = AppCurves.standard;
  static const Curve spring = AppCurves.spring;
}
