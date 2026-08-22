import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/tokens/app_typography.dart';

void main() {
  group('AppTypography Token & Fallback Tests', () {
    test('defines correct multi-script fallback chain', () {
      expect(
        AppTypography.fallbackChain,
        equals(const [
          'Inter',
          'KantumruyPro',
          'NotoSansSC',
          'Roboto',
          'sans-serif',
        ]),
      );
    });

    test('static constants have correct default Inter family and fallback chain', () {
      const styles = [
        AppTypography.displayLarge,
        AppTypography.titleLarge,
        AppTypography.titleMedium,
        AppTypography.bodyLarge,
        AppTypography.bodyMedium,
        AppTypography.bodySmall,
      ];

      for (final style in styles) {
        expect(style.fontFamily, equals('Inter'));
        expect(style.fontFamilyFallback, equals(AppTypography.fallbackChain));
      }
    });

    test('static constants preserve exact baseline metrics and weights', () {
      // displayLarge
      expect(AppTypography.displayLarge.fontSize, 32.0);
      expect(AppTypography.displayLarge.fontWeight, FontWeight.w800);
      expect(AppTypography.displayLarge.letterSpacing, -0.75);
      expect(AppTypography.displayLarge.height, 1.25);

      // titleLarge
      expect(AppTypography.titleLarge.fontSize, 20.0);
      expect(AppTypography.titleLarge.fontWeight, FontWeight.w600);
      expect(AppTypography.titleLarge.letterSpacing, -0.2);
      expect(AppTypography.titleLarge.height, 1.4);

      // titleMedium
      expect(AppTypography.titleMedium.fontSize, 16.0);
      expect(AppTypography.titleMedium.fontWeight, FontWeight.w600);
      expect(AppTypography.titleMedium.letterSpacing, 0.0);
      expect(AppTypography.titleMedium.height, 1.45);

      // bodyLarge
      expect(AppTypography.bodyLarge.fontSize, 16.0);
      expect(AppTypography.bodyLarge.fontWeight, FontWeight.w400);
      expect(AppTypography.bodyLarge.letterSpacing, 0.15);
      expect(AppTypography.bodyLarge.height, 1.5);

      // bodyMedium
      expect(AppTypography.bodyMedium.fontSize, 14.0);
      expect(AppTypography.bodyMedium.fontWeight, FontWeight.w400);
      expect(AppTypography.bodyMedium.letterSpacing, 0.25);
      expect(AppTypography.bodyMedium.height, 1.5);

      // bodySmall
      expect(AppTypography.bodySmall.fontSize, 12.0);
      expect(AppTypography.bodySmall.fontWeight, FontWeight.w400);
      expect(AppTypography.bodySmall.letterSpacing, 0.4);
      expect(AppTypography.bodySmall.height, 1.4);
    });

    test('preserves compile-time const identity', () {
      const s1 = AppTypography.displayLarge;
      const s2 = AppTypography.displayLarge;
      expect(identical(s1, s2), isTrue);

      const t1 = AppTypography.titleLarge;
      const t2 = AppTypography.titleLarge;
      expect(identical(t1, t2), isTrue);
    });
  });

  group('AppTypography.forLocale() Script-Adaptive Metrics', () {
    test('returns Inter defaults for English (en)', () {
      final en = AppTypography.forLocale(const Locale('en'));
      expect(en.fontFamily, equals('Inter'));
      expect(en.fontFamilyFallback, equals(AppTypography.fallbackChain));
      expect(en.displayLarge.fontSize, 32.0);
      expect(en.displayLarge.letterSpacing, -0.75);
      expect(en.displayLarge.height, 1.25);
      expect(en.bodyMedium.letterSpacing, 0.25);
      expect(en.bodyMedium.height, 1.5);
    });

    test('returns KantumruyPro with tall line-height (>= 1.55) and zero tracking for Khmer (km)', () {
      final km = AppTypography.forLocale(const Locale('km'));
      expect(km.fontFamily, equals('KantumruyPro'));
      expect(km.fontFamilyFallback.first, equals('KantumruyPro'));

      final styles = [
        km.displayLarge,
        km.titleLarge,
        km.titleMedium,
        km.bodyLarge,
        km.bodyMedium,
        km.bodySmall,
      ];

      for (final s in styles) {
        expect(s.fontFamily, equals('KantumruyPro'));
        expect(s.letterSpacing, equals(0.0), reason: 'Khmer script requires 0 tracking to avoid broken ligatures');
        expect(s.height, greaterThanOrEqualTo(1.55), reason: 'Khmer script diacritics require line-height >= 1.55');
      }
    });

    test('returns NotoSansSC with CJK metrics and zero tracking for Chinese (zh)', () {
      final zh = AppTypography.forLocale(const Locale('zh'));
      expect(zh.fontFamily, equals('NotoSansSC'));
      expect(zh.fontFamilyFallback.first, equals('NotoSansSC'));

      final styles = [
        zh.displayLarge,
        zh.titleLarge,
        zh.titleMedium,
        zh.bodyLarge,
        zh.bodyMedium,
        zh.bodySmall,
      ];

      for (final s in styles) {
        expect(s.fontFamily, equals('NotoSansSC'));
        expect(s.letterSpacing, equals(0.0), reason: 'CJK ideographs require zero tracking');
        expect(s.height, inInclusiveRange(1.35, 1.55));
      }
    });

    test('falls back to default English configuration for unknown or unhandled locales', () {
      final fr = AppTypography.forLocale(const Locale('fr'));
      expect(fr.fontFamily, equals('Inter'));
      expect(fr.fontFamilyFallback, equals(AppTypography.fallbackChain));
      expect(fr.displayLarge.letterSpacing, -0.75);
    });
  });

  group('AppTypographyData & toTextTheme() Bridge', () {
    test('converts AppTypographyData into a valid Material TextTheme', () {
      final data = AppTypography.forLocale(const Locale('km'));
      final textTheme = data.toTextTheme();

      expect(textTheme.displayLarge?.fontFamily, equals('KantumruyPro'));
      expect(textTheme.titleLarge?.fontFamily, equals('KantumruyPro'));
      expect(textTheme.titleMedium?.fontFamily, equals('KantumruyPro'));
      expect(textTheme.bodyLarge?.fontFamily, equals('KantumruyPro'));
      expect(textTheme.bodyMedium?.fontFamily, equals('KantumruyPro'));
      expect(textTheme.bodySmall?.fontFamily, equals('KantumruyPro'));

      expect(textTheme.displayLarge?.height, 1.55);
      expect(textTheme.bodyMedium?.height, 1.6);
      expect(textTheme.bodyMedium?.letterSpacing, 0.0);
    });
  });
}
