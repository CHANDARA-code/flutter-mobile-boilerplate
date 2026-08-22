import 'package:flutter/services.dart';

abstract class AppHaptics {
  /// Global master switch to toggle haptic feedback across the application.
  static bool enabled = true;

  /// Selection click for discrete controls (switches, checkboxes, radios, tabs, segments).
  static Future<void> selection() async {
    if (!enabled) return;
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  /// Light impact for standard button presses, sliders, dismiss actions, icons.
  static Future<void> light() async {
    if (!enabled) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  /// Medium impact for confirmations, destructive modal triggers, important actions.
  static Future<void> medium() async {
    if (!enabled) return;
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  /// Heavy impact for error states, critical warnings, swipe-to-delete.
  static Future<void> heavy() async {
    if (!enabled) return;
    try {
      await HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  /// Composite feedback for success confirmations.
  static Future<void> success() async {
    if (!enabled) return;
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  /// Composite feedback for warning alerts.
  static Future<void> warning() async {
    if (!enabled) return;
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  /// Composite feedback for error alerts.
  static Future<void> error() async {
    if (!enabled) return;
    try {
      await HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  /// Generic device vibration pattern.
  static Future<void> vibrate() async {
    if (!enabled) return;
    try {
      await HapticFeedback.vibrate();
    } catch (_) {}
  }
}
