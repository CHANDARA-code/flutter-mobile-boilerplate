import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/tokens/app_typography.dart';

void main() {
  group('AppTypography Platform Adaptation - Android +1.0sp Body Nudge', () {
    test('applies +1.0sp nudge exclusively to body styles on Android for English (en)', () {
      final data = AppTypography.forLocale(
        const Locale('en'),
        platform: TargetPlatform.android,
      );

      // Body styles must receive +1.0sp nudge
      expect(data.bodyLarge.fontSize, equals(17.0));
      expect(data.bodyMedium.fontSize, equals(15.0));
      expect(data.bodySmall.fontSize, equals(13.0));

      // Headings and titles must remain unchanged at baseline
      expect(data.displayLarge.fontSize, equals(32.0));
      expect(data.titleLarge.fontSize, equals(20.0));
      expect(data.titleMedium.fontSize, equals(16.0));

      // Weights, line-heights, tracking, and fallback chains must be preserved
      expect(data.bodyLarge.fontWeight, equals(FontWeight.w400));
      expect(data.bodyLarge.letterSpacing, equals(0.15));
      expect(data.bodyLarge.height, equals(1.5));
      expect(data.bodyLarge.fontFamilyFallback, equals(AppTypography.fallbackChain));

      expect(data.bodyMedium.fontWeight, equals(FontWeight.w400));
      expect(data.bodyMedium.letterSpacing, equals(0.25));
      expect(data.bodyMedium.height, equals(1.5));

      expect(data.bodySmall.fontWeight, equals(FontWeight.w400));
      expect(data.bodySmall.letterSpacing, equals(0.4));
      expect(data.bodySmall.height, equals(1.4));
    });

    test('preserves baseline token values on iOS (no nudge applied)', () {
      final data = AppTypography.forLocale(
        const Locale('en'),
        platform: TargetPlatform.iOS,
      );

      // Body styles must match baseline
      expect(data.bodyLarge.fontSize, equals(16.0));
      expect(data.bodyMedium.fontSize, equals(14.0));
      expect(data.bodySmall.fontSize, equals(12.0));

      // Headings and titles must match baseline
      expect(data.displayLarge.fontSize, equals(32.0));
      expect(data.titleLarge.fontSize, equals(20.0));
      expect(data.titleMedium.fontSize, equals(16.0));
    });

    test('preserves baseline values on desktop and web platforms (macOS, Windows, Linux, Fuchsia)', () {
      final desktopPlatforms = [
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ];

      for (final plat in desktopPlatforms) {
        final data = AppTypography.forLocale(
          const Locale('en'),
          platform: plat,
        );

        expect(data.bodyLarge.fontSize, equals(16.0), reason: 'Failed on $plat');
        expect(data.bodyMedium.fontSize, equals(14.0), reason: 'Failed on $plat');
        expect(data.bodySmall.fontSize, equals(12.0), reason: 'Failed on $plat');
        expect(data.displayLarge.fontSize, equals(32.0), reason: 'Failed on $plat');
        expect(data.titleLarge.fontSize, equals(20.0), reason: 'Failed on $plat');
        expect(data.titleMedium.fontSize, equals(16.0), reason: 'Failed on $plat');
      }
    });

    test('defaults platform to defaultTargetPlatform when platform parameter is omitted', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        final iosData = AppTypography.forLocale(const Locale('en'));
        expect(iosData.bodyLarge.fontSize, equals(16.0));
        expect(iosData.bodyMedium.fontSize, equals(14.0));
        expect(iosData.bodySmall.fontSize, equals(12.0));
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        final androidData = AppTypography.forLocale(const Locale('en'));
        expect(androidData.bodyLarge.fontSize, equals(17.0));
        expect(androidData.bodyMedium.fontSize, equals(15.0));
        expect(androidData.bodySmall.fontSize, equals(13.0));
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });

  group('AppTypography Multi-Script Composition with Platform Nudge', () {
    test('Khmer (km) preserves tall line heights (>= 1.55) and zero tracking with Android +1sp nudge', () {
      final data = AppTypography.forLocale(
        const Locale('km'),
        platform: TargetPlatform.android,
      );

      expect(data.fontFamily, equals('KantumruyPro'));
      expect(data.fontFamilyFallback.first, equals('KantumruyPro'));

      // Android +1sp body nudge
      expect(data.bodyLarge.fontSize, equals(17.0));
      expect(data.bodyMedium.fontSize, equals(15.0));
      expect(data.bodySmall.fontSize, equals(13.0));

      // Headings remain at baseline
      expect(data.displayLarge.fontSize, equals(32.0));
      expect(data.titleLarge.fontSize, equals(20.0));
      expect(data.titleMedium.fontSize, equals(16.0));

      // Invariants: zero tracking & tall line heights
      final allStyles = [
        data.displayLarge,
        data.titleLarge,
        data.titleMedium,
        data.bodyLarge,
        data.bodyMedium,
        data.bodySmall,
      ];

      for (final style in allStyles) {
        expect(style.fontFamily, equals('KantumruyPro'));
        expect(style.letterSpacing, equals(0.0), reason: 'Khmer requires 0.0 letterSpacing');
        expect(style.height, greaterThanOrEqualTo(1.55), reason: 'Khmer requires line-height >= 1.55');
      }

      expect(data.bodyLarge.height, equals(1.6));
      expect(data.bodyMedium.height, equals(1.6));
      expect(data.bodySmall.height, equals(1.55));
    });

    test('Khmer (km) on iOS preserves baseline font sizes with tall line heights and zero tracking', () {
      final data = AppTypography.forLocale(
        const Locale('km'),
        platform: TargetPlatform.iOS,
      );

      expect(data.bodyLarge.fontSize, equals(16.0));
      expect(data.bodyMedium.fontSize, equals(14.0));
      expect(data.bodySmall.fontSize, equals(12.0));
      expect(data.displayLarge.fontSize, equals(32.0));

      expect(data.bodyLarge.height, equals(1.6));
      expect(data.bodyLarge.letterSpacing, equals(0.0));
    });

    test('Chinese (zh) preserves CJK line heights (1.35-1.50) and zero tracking with Android +1sp nudge', () {
      final data = AppTypography.forLocale(
        const Locale('zh'),
        platform: TargetPlatform.android,
      );

      expect(data.fontFamily, equals('NotoSansSC'));
      expect(data.fontFamilyFallback.first, equals('NotoSansSC'));

      // Android +1sp body nudge
      expect(data.bodyLarge.fontSize, equals(17.0));
      expect(data.bodyMedium.fontSize, equals(15.0));
      expect(data.bodySmall.fontSize, equals(13.0));

      // Headings remain at baseline
      expect(data.displayLarge.fontSize, equals(32.0));
      expect(data.titleLarge.fontSize, equals(20.0));
      expect(data.titleMedium.fontSize, equals(16.0));

      // Invariants: zero tracking & CJK line heights
      final allStyles = [
        data.displayLarge,
        data.titleLarge,
        data.titleMedium,
        data.bodyLarge,
        data.bodyMedium,
        data.bodySmall,
      ];

      for (final style in allStyles) {
        expect(style.fontFamily, equals('NotoSansSC'));
        expect(style.letterSpacing, equals(0.0), reason: 'CJK requires 0.0 letterSpacing');
        expect(style.height, inInclusiveRange(1.35, 1.55));
      }

      expect(data.bodyLarge.height, equals(1.5));
      expect(data.bodyMedium.height, equals(1.5));
      expect(data.bodySmall.height, equals(1.4));
    });

    test('Chinese (zh) on iOS preserves baseline font sizes with CJK line heights and zero tracking', () {
      final data = AppTypography.forLocale(
        const Locale('zh'),
        platform: TargetPlatform.iOS,
      );

      expect(data.bodyLarge.fontSize, equals(16.0));
      expect(data.bodyMedium.fontSize, equals(14.0));
      expect(data.bodySmall.fontSize, equals(12.0));
      expect(data.displayLarge.fontSize, equals(32.0));

      expect(data.bodyLarge.height, equals(1.5));
      expect(data.bodyLarge.letterSpacing, equals(0.0));
    });
  });

  group('toTextTheme() Material Theme Bridge with Platform Adaptation', () {
    test('accurately mirrors Android nudged typography in Material TextTheme', () {
      final data = AppTypography.forLocale(
        const Locale('en'),
        platform: TargetPlatform.android,
      );
      final textTheme = data.toTextTheme();

      expect(textTheme.bodyLarge?.fontSize, equals(17.0));
      expect(textTheme.bodyMedium?.fontSize, equals(15.0));
      expect(textTheme.bodySmall?.fontSize, equals(13.0));
      expect(textTheme.displayLarge?.fontSize, equals(32.0));
      expect(textTheme.titleLarge?.fontSize, equals(20.0));
      expect(textTheme.titleMedium?.fontSize, equals(16.0));
    });

    test('accurately mirrors iOS baseline typography in Material TextTheme', () {
      final data = AppTypography.forLocale(
        const Locale('en'),
        platform: TargetPlatform.iOS,
      );
      final textTheme = data.toTextTheme();

      expect(textTheme.bodyLarge?.fontSize, equals(16.0));
      expect(textTheme.bodyMedium?.fontSize, equals(14.0));
      expect(textTheme.bodySmall?.fontSize, equals(12.0));
      expect(textTheme.displayLarge?.fontSize, equals(32.0));
    });

    test('accurately mirrors Khmer multi-script typography in Material TextTheme', () {
      final data = AppTypography.forLocale(
        const Locale('km'),
        platform: TargetPlatform.android,
      );
      final textTheme = data.toTextTheme();

      expect(textTheme.bodyLarge?.fontFamily, equals('KantumruyPro'));
      expect(textTheme.bodyLarge?.fontSize, equals(17.0));
      expect(textTheme.bodyLarge?.height, equals(1.6));
      expect(textTheme.bodyLarge?.letterSpacing, equals(0.0));

      expect(textTheme.displayLarge?.fontFamily, equals('KantumruyPro'));
      expect(textTheme.displayLarge?.fontSize, equals(32.0));
      expect(textTheme.displayLarge?.height, equals(1.55));
    });
  });
}
