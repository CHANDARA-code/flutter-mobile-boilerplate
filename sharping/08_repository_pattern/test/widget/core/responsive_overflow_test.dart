// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/atoms/app_text.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/core/design_system/tokens/app_text_scaler.dart';
import 'package:repository_pattern/core/design_system/tokens/app_typography.dart';

/// Wraps a widget in a constrained, scaled root that mimics the MaterialApp
/// builder applying AppTextScaler.clamp.
Widget buildScaledApp({
  required Widget child,
  required double viewportWidth,
  required double textScale,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: Size(viewportWidth, 800),
      textScaler: TextScaler.linear(textScale),
    ),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, appChild) {
        final clamped = AppTextScaler.clamp(MediaQuery.textScalerOf(context));
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: clamped),
          child: appChild!,
        );
      },
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('Responsive overflow — 320px × 1.4× scale', () {
    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
    });

    // Reset surface size after each test to prevent leaking narrow 320px
    // surface into subsequent tests running in the same suite.
    tearDown(() async {
      await TestWidgetsFlutterBinding.instance.setSurfaceSize(null);
    });

    testWidgets('AppText displayLarge renders within 320px at scale 1.4×',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 800));
      await tester.pumpWidget(
        buildScaledApp(
          viewportWidth: 320,
          textScale: 1.4,
          child: const SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(8),
              child: AppText(
                'Design System Showcase',
                variant: AppTextVariant.displayLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Should have no overflow errors
      expect(tester.takeException(), isNull);
    });

    testWidgets('AppText with all variants renders overflow-free at 320px × 1.4×',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 800));
      await tester.pumpWidget(
        buildScaledApp(
          viewportWidth: 320,
          textScale: 1.4,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: AppTextVariant.values.map((variant) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: AppText(
                      '${variant.name}: Design System Boilerplate',
                      variant: variant,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('textScaler > 1.4 is clamped to 1.4× — no overflow at 320px',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 800));
      // Simulate a device set to extreme 3.0× accessibility scale
      await tester.pumpWidget(
        buildScaledApp(
          viewportWidth: 320,
          textScale: 3.0, // ← will be clamped to 1.4×
          child: const SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: AppText(
                'Accessibility scale clamped to 1.4×',
                variant: AppTextVariant.bodyLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('context.textScaleFactor returns clamped value at 1.4×',
        (tester) async {
      double? capturedScale;
      await tester.binding.setSurfaceSize(const Size(320, 800));
      await tester.pumpWidget(
        buildScaledApp(
          viewportWidth: 320,
          textScale: 1.4,
          child: Builder(
            builder: (context) {
              // Directly use the clampedValue utility
              capturedScale = AppTextScaler.clampedValue(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(capturedScale, closeTo(AppTextScaler.maxScale, 0.001));
    });

    testWidgets('AppTypography.forLocale line heights render cleanly at 320px × 1.4×',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 800));
      for (final locale in [
        const Locale('en'),
        const Locale('km'),
        const Locale('zh'),
      ]) {
        final typo = AppTypography.forLocale(locale);
        await tester.pumpWidget(
          buildScaledApp(
            viewportWidth: 320,
            textScale: 1.4,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Display — ${locale.languageCode}', style: typo.displayLarge),
                  Text('Title   — ${locale.languageCode}', style: typo.titleLarge),
                  Text('Body    — ${locale.languageCode}', style: typo.bodyMedium),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Locale ${locale.languageCode} should not overflow at 320px × 1.4×',
        );
      }
    });
  });
}
