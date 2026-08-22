import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/tokens/tokens.dart';

void main() {
  group('AppDurations Tests', () {
    test('AppDurations constants match expected duration specifications', () {
      expect(AppDurations.fast, const Duration(milliseconds: 150));
      expect(AppDurations.normal, const Duration(milliseconds: 250));
      expect(AppDurations.slow, const Duration(milliseconds: 400));
    });

    test('AppDurations hierarchy maintains monotonic ordering', () {
      expect(AppDurations.fast < AppDurations.normal, isTrue);
      expect(AppDurations.normal < AppDurations.slow, isTrue);
      expect(AppDurations.fast.inMilliseconds, equals(150));
      expect(AppDurations.normal.inMilliseconds, equals(250));
      expect(AppDurations.slow.inMilliseconds, equals(400));
    });
  });

  group('AppCurves Tests', () {
    test('AppCurves constants match expected flutter animation curves', () {
      expect(AppCurves.emphasized, equals(Curves.easeInOutCubicEmphasized));
      expect(AppCurves.decelerate, equals(Curves.easeOutCubic));
      expect(AppCurves.standard, equals(Curves.easeInOutCubic));
      expect(AppCurves.spring, equals(Curves.elasticOut));
    });

    test('AppCurves endpoints evaluate to valid boundary conditions', () {
      expect(AppCurves.emphasized.transform(0.0), closeTo(0.0, 0.001));
      expect(AppCurves.emphasized.transform(1.0), closeTo(1.0, 0.001));

      expect(AppCurves.decelerate.transform(0.0), closeTo(0.0, 0.001));
      expect(AppCurves.decelerate.transform(1.0), closeTo(1.0, 0.001));

      expect(AppCurves.standard.transform(0.0), closeTo(0.0, 0.001));
      expect(AppCurves.standard.transform(1.0), closeTo(1.0, 0.001));

      expect(AppCurves.spring.transform(0.0), closeTo(0.0, 0.001));
      expect(AppCurves.spring.transform(1.0), closeTo(1.0, 0.001));
    });

    test('AppCurves intermediate transitions follow expected monotonicity/smoothness', () {
      final midStandard = AppCurves.standard.transform(0.5);
      expect(midStandard, closeTo(0.5, 0.05));

      final midDecelerate = AppCurves.decelerate.transform(0.5);
      expect(midDecelerate > 0.5, isTrue);

      final tQuarter = AppCurves.standard.transform(0.25);
      final tHalf = AppCurves.standard.transform(0.5);
      final tThreeQuarter = AppCurves.standard.transform(0.75);
      expect(tQuarter < tHalf, isTrue);
      expect(tHalf < tThreeQuarter, isTrue);
    });
  });

  group('AppMotion Alias Tests', () {
    test('AppMotion aliases accurately reference AppDurations and AppCurves', () {
      expect(AppMotion.fast, equals(AppDurations.fast));
      expect(AppMotion.normal, equals(AppDurations.normal));
      expect(AppMotion.slow, equals(AppDurations.slow));

      expect(AppMotion.emphasized, equals(AppCurves.emphasized));
      expect(AppMotion.decelerate, equals(AppCurves.decelerate));
      expect(AppMotion.standard, equals(AppCurves.standard));
      expect(AppMotion.spring, equals(AppCurves.spring));
    });
  });
}
