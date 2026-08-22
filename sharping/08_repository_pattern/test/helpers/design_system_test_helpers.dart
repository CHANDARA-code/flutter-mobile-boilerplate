import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';

/// Standard viewport breakpoint sizes for testing responsive widgets.
abstract class TestBreakpoints {
  static const Size mobile = Size(390.0, 844.0);
  static const Size tablet = Size(834.0, 1194.0);
  static const Size desktop = Size(1440.0, 900.0);
}

/// Central design system testing extension providing unified setup, hover simulation,
/// touch target assertion, and responsive viewport pumping.
extension DesignSystemTesterExtension on WidgetTester {
  /// Pumps a design system widget with full theme, theme extensions, scaffold, and optional sizing.
  Future<void> pumpDesignSystemWidget(
    Widget child, {
    ThemeMode themeMode = ThemeMode.light,
    Size? surfaceSize,
    Duration? pumpDuration,
    bool wrapInScaffold = true,
  }) async {
    if (surfaceSize != null) {
      view.physicalSize = surfaceSize;
      view.devicePixelRatio = 1.0;
      addTearDown(view.resetPhysicalSize);
      addTearDown(view.resetDevicePixelRatio);
    }

    await pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        home: wrapInScaffold ? Scaffold(body: child) : child,
      ),
    );

    if (pumpDuration != null) {
      await pump(pumpDuration);
    } else {
      await pump();
    }
  }

  /// Injects a pointer device to simulate mouse hover over the widget found by [finder].
  Future<TestGesture> simulateHover(Finder finder) async {
    final TestGesture gesture = await createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(getCenter(finder));
    await pump();
    return gesture;
  }

  /// Asserts that the widget found by [finder] satisfies the minimum accessible touch target.
  void expectMinTouchTarget(
    Finder finder, {
    double minWidth = 48.0,
    double minHeight = 48.0,
  }) {
    final Size size = getSize(finder);
    expect(
      size.width,
      greaterThanOrEqualTo(minWidth),
      reason: 'Touch target width (${size.width}) is smaller than minimum required ($minWidth)',
    );
    expect(
      size.height,
      greaterThanOrEqualTo(minHeight),
      reason: 'Touch target height (${size.height}) is smaller than minimum required ($minHeight)',
    );
  }
}
