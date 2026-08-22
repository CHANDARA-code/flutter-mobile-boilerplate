import 'package:flutter/services.dart';

/// Centralized haptic feedback tokens for the design system.
///
/// All interactive components should trigger haptics via this class
/// to ensure a consistent, platform-native tactile feel across the app.
///
/// Usage:
/// ```dart
/// AppHaptics.selection(); // on tab/segment/chip switch
/// AppHaptics.light();     // on button press
/// AppHaptics.success();   // on form submit success
/// AppHaptics.error();     // on validation failure
/// ```
abstract class AppHaptics {
  /// Light selection click — tabs, segmented controls, chips, radio buttons.
  static Future<void> selection() =>
      HapticFeedback.selectionClick();

  /// Light impact — standard button presses, icon buttons, toggles.
  static Future<void> light() =>
      HapticFeedback.lightImpact();

  /// Medium impact — FAB press, primary CTA, pull-to-refresh release.
  static Future<void> medium() =>
      HapticFeedback.mediumImpact();

  /// Heavy impact — destructive action confirmation, hard error.
  static Future<void> heavy() =>
      HapticFeedback.heavyImpact();

  /// Success feedback — form submit success, post created, cache cleared.
  /// Maps to light impact (platform haptics don't have a dedicated "success").
  static Future<void> success() =>
      HapticFeedback.lightImpact();

  /// Error feedback — form validation failure, network error.
  /// Maps to heavy impact for a noticeable error signal.
  static Future<void> error() =>
      HapticFeedback.heavyImpact();

  /// Warning feedback — cautionary action, info alert dismissal.
  static Future<void> warning() =>
      HapticFeedback.mediumImpact();

  /// Vibrate — long press, context menu open.
  static Future<void> longPress() =>
      HapticFeedback.vibrate();
}
