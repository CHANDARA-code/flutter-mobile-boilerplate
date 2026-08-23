import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/tokens/app_text_scaler.dart';

void main() {
  group('AppTextScaler — clamping boundaries', () {
    test('scale below min (0.5×) is clamped up to minScale (0.85)', () {
      const source = TextScaler.linear(0.5);
      final clamped = AppTextScaler.clamp(source);
      expect(clamped.scale(1.0), closeTo(AppTextScaler.minScale, 0.001));
    });

    test('scale above max (2.0×) is clamped down to maxScale (1.4)', () {
      const source = TextScaler.linear(2.0);
      final clamped = AppTextScaler.clamp(source);
      expect(clamped.scale(1.0), closeTo(AppTextScaler.maxScale, 0.001));
    });

    test('scale within range (1.1×) passes through unchanged', () {
      const source = TextScaler.linear(1.1);
      final clamped = AppTextScaler.clamp(source);
      expect(clamped.scale(1.0), closeTo(1.1, 0.001));
    });

    test('scale at exact minScale (0.85×) passes through', () {
      const source = TextScaler.linear(AppTextScaler.minScale);
      final clamped = AppTextScaler.clamp(source);
      expect(clamped.scale(1.0), closeTo(AppTextScaler.minScale, 0.001));
    });

    test('scale at exact maxScale (1.4×) passes through', () {
      const source = TextScaler.linear(AppTextScaler.maxScale);
      final clamped = AppTextScaler.clamp(source);
      expect(clamped.scale(1.0), closeTo(AppTextScaler.maxScale, 0.001));
    });

    test('scale of 1.0 (no zoom) passes through', () {
      const source = TextScaler.noScaling;
      final clamped = AppTextScaler.clamp(source);
      expect(clamped.scale(1.0), closeTo(1.0, 0.001));
    });

    test('constants: minScale=0.85, maxScale=1.4', () {
      expect(AppTextScaler.minScale, 0.85);
      expect(AppTextScaler.maxScale, 1.40);
    });
  });
}
