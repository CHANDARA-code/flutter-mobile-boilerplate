import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/app.dart';
import 'package:repository_pattern/core/design_system/tokens/app_text_scaler.dart';
import 'package:repository_pattern/core/extensions/context_extensions.dart';

void main() {
  group('AppTextScaler Constants & Configuration', () {
    test('defines correct safe min and max scale factors', () {
      expect(AppTextScaler.minScaleFactor, equals(0.85));
      expect(AppTextScaler.maxScaleFactor, equals(1.40));
    });
  });

  group('AppTextScaler.clamp(TextScaler) Clamping Rules', () {
    test('clamps underflow scale factors (0.50x) up to minScaleFactor (0.85x)', () {
      const baseScaler = TextScaler.linear(0.50);
      final clamped = AppTextScaler.clamp(baseScaler);

      expect(clamped.scale(1.0), closeTo(0.85, 0.0001));
      expect(clamped.scale(16.0), closeTo(13.6, 0.0001));
    });

    test('clamps extreme underflow scale factors (0.10x) up to minScaleFactor (0.85x)', () {
      const baseScaler = TextScaler.linear(0.10);
      final clamped = AppTextScaler.clamp(baseScaler);

      expect(clamped.scale(1.0), closeTo(0.85, 0.0001));
      expect(clamped.scale(20.0), closeTo(17.0, 0.0001));
    });

    test('clamps overflow scale factors (2.00x) down to maxScaleFactor (1.40x)', () {
      const baseScaler = TextScaler.linear(2.00);
      final clamped = AppTextScaler.clamp(baseScaler);

      expect(clamped.scale(1.0), closeTo(1.40, 0.0001));
      expect(clamped.scale(16.0), closeTo(22.4, 0.0001));
    });

    test('clamps extreme overflow scale factors (3.50x) down to maxScaleFactor (1.40x)', () {
      const baseScaler = TextScaler.linear(3.50);
      final clamped = AppTextScaler.clamp(baseScaler);

      expect(clamped.scale(1.0), closeTo(1.40, 0.0001));
      expect(clamped.scale(20.0), closeTo(28.0, 0.0001));
    });

    test('passes through scale factors within bounds (1.10x) unaltered', () {
      const baseScaler = TextScaler.linear(1.10);
      final clamped = AppTextScaler.clamp(baseScaler);

      expect(clamped.scale(1.0), closeTo(1.10, 0.0001));
      expect(clamped.scale(16.0), closeTo(17.6, 0.0001));
    });

    test('passes through 1.0x (noScaling / default) unaltered', () {
      const baseScaler = TextScaler.noScaling;
      final clamped = AppTextScaler.clamp(baseScaler);

      expect(clamped.scale(1.0), equals(1.0));
      expect(clamped.scale(16.0), equals(16.0));
    });

    test('preserves exact boundary scale factors (0.85x and 1.40x)', () {
      const lowerBoundary = TextScaler.linear(0.85);
      final clampedLower = AppTextScaler.clamp(lowerBoundary);
      expect(clampedLower.scale(1.0), closeTo(0.85, 0.0001));

      const upperBoundary = TextScaler.linear(1.40);
      final clampedUpper = AppTextScaler.clamp(upperBoundary);
      expect(clampedUpper.scale(1.0), closeTo(1.40, 0.0001));
    });
  });

  group('AppTextScaler.clampScale(double) Numeric Clamping', () {
    test('clamps numeric values accurately across edge cases', () {
      expect(AppTextScaler.clampScale(0.0), equals(0.85));
      expect(AppTextScaler.clampScale(0.50), equals(0.85));
      expect(AppTextScaler.clampScale(0.849), equals(0.85));
      expect(AppTextScaler.clampScale(0.85), equals(0.85));
      expect(AppTextScaler.clampScale(1.00), equals(1.00));
      expect(AppTextScaler.clampScale(1.10), equals(1.10));
      expect(AppTextScaler.clampScale(1.25), equals(1.25));
      expect(AppTextScaler.clampScale(1.40), equals(1.40));
      expect(AppTextScaler.clampScale(1.401), equals(1.40));
      expect(AppTextScaler.clampScale(2.00), equals(1.40));
      expect(AppTextScaler.clampScale(5.00), equals(1.40));
    });
  });

  group('AppTextScaler.scaleFactorOf & context.textScaleFactor in Widget Tree', () {
    testWidgets('resolves and clamps underflow scale factor in BuildContext', (tester) async {
      double? resolvedDirect;
      double? resolvedExtension;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(0.50)),
          child: Builder(
            builder: (context) {
              resolvedDirect = AppTextScaler.scaleFactorOf(context);
              resolvedExtension = context.textScaleFactor;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolvedDirect, closeTo(0.85, 0.0001));
      expect(resolvedExtension, closeTo(0.85, 0.0001));
    });

    testWidgets('resolves and clamps overflow scale factor in BuildContext', (tester) async {
      double? resolvedDirect;
      double? resolvedExtension;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.50)),
          child: Builder(
            builder: (context) {
              resolvedDirect = AppTextScaler.scaleFactorOf(context);
              resolvedExtension = context.textScaleFactor;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolvedDirect, closeTo(1.40, 0.0001));
      expect(resolvedExtension, closeTo(1.40, 0.0001));
    });

    testWidgets('resolves valid in-bounds scale factor in BuildContext', (tester) async {
      double? resolvedDirect;
      double? resolvedExtension;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.20)),
          child: Builder(
            builder: (context) {
              resolvedDirect = AppTextScaler.scaleFactorOf(context);
              resolvedExtension = context.textScaleFactor;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolvedDirect, closeTo(1.20, 0.0001));
      expect(resolvedExtension, closeTo(1.20, 0.0001));
    });

    testWidgets('resolves default scale factor (1.0x) in BuildContext', (tester) async {
      double? resolvedDirect;
      double? resolvedExtension;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.noScaling),
          child: Builder(
            builder: (context) {
              resolvedDirect = AppTextScaler.scaleFactorOf(context);
              resolvedExtension = context.textScaleFactor;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolvedDirect, equals(1.0));
      expect(resolvedExtension, equals(1.0));
    });
  });

  group('RepositoryApp Root Level Font Scale Clamping', () {
    testWidgets('clamps root MaterialApp text scaling when device accessibility is 2.50x', (tester) async {
      double? ambientScaleFactor;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.50)),
          child: RepositoryApp(
            home: Builder(
              builder: (context) {
                ambientScaleFactor = MediaQuery.textScalerOf(context).scale(1.0);
                return const Scaffold(body: Text('Scale Test'));
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(ambientScaleFactor, closeTo(1.40, 0.0001));
    });

    testWidgets('clamps root MaterialApp text scaling when device accessibility is 0.40x', (tester) async {
      double? ambientScaleFactor;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(0.40)),
          child: RepositoryApp(
            home: Builder(
              builder: (context) {
                ambientScaleFactor = MediaQuery.textScalerOf(context).scale(1.0);
                return const Scaffold(body: Text('Scale Test'));
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(ambientScaleFactor, closeTo(0.85, 0.0001));
    });
  });
}
