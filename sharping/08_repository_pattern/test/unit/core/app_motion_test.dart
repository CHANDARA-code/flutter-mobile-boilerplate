import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/tokens/app_motion.dart';

void main() {
  group('AppDurations', () {
    test('fast is 150ms', () {
      expect(AppDurations.fast, const Duration(milliseconds: 150));
    });

    test('normal is 250ms', () {
      expect(AppDurations.normal, const Duration(milliseconds: 250));
    });

    test('slow is 400ms', () {
      expect(AppDurations.slow, const Duration(milliseconds: 400));
    });

    test('xslow is 600ms', () {
      expect(AppDurations.xslow, const Duration(milliseconds: 600));
    });

    test('durations are in ascending order', () {
      expect(AppDurations.fast < AppDurations.normal, isTrue);
      expect(AppDurations.normal < AppDurations.slow, isTrue);
      expect(AppDurations.slow < AppDurations.xslow, isTrue);
    });
  });

  group('AppMotion presets', () {
    test('micro uses fast duration', () {
      expect(AppMotion.micro.duration, AppDurations.fast);
    });

    test('standard uses normal duration', () {
      expect(AppMotion.standard.duration, AppDurations.normal);
    });

    test('reveal uses slow duration', () {
      expect(AppMotion.reveal.duration, AppDurations.slow);
    });

    test('exit uses normal duration', () {
      expect(AppMotion.exit.duration, AppDurations.normal);
    });

    test('spring uses slow duration', () {
      expect(AppMotion.spring.duration, AppDurations.slow);
    });

    test('all presets have non-null curve', () {
      for (final preset in [
        AppMotion.micro,
        AppMotion.standard,
        AppMotion.reveal,
        AppMotion.exit,
        AppMotion.spring,
      ]) {
        expect(preset.curve, isNotNull);
      }
    });

    test('AppMotion can be constructed with custom duration and curve', () {
      const motion = AppMotion(
        duration: Duration(milliseconds: 300),
        curve: AppCurves.decelerate,
      );
      expect(motion.duration, const Duration(milliseconds: 300));
      expect(motion.curve, AppCurves.decelerate);
    });
  });

  group('AppCurves', () {
    test('all curves are non-null', () {
      expect(AppCurves.decelerate, isNotNull);
      expect(AppCurves.accelerate, isNotNull);
      expect(AppCurves.emphasized, isNotNull);
      expect(AppCurves.spring, isNotNull);
      expect(AppCurves.linear, isNotNull);
    });
  });
}
