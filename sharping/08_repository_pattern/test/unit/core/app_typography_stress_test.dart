import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/core/design_system/tokens/app_typography.dart';

void main() {
  group('Empirical Challenge 1: Fallback Chain Completeness & Ordering', () {
    const expectedChain = [
      'Inter',
      'KantumruyPro',
      'NotoSansSC',
      'Roboto',
      'sans-serif',
    ];

    test('AppTypography.fallbackChain matches exact specification', () {
      expect(AppTypography.fallbackChain, equals(expectedChain));
      expect(AppTypography.fallbackChain.length, equals(5));
      expect(AppTypography.fallbackChain[0], equals('Inter'));
      expect(AppTypography.fallbackChain[1], equals('KantumruyPro'));
      expect(AppTypography.fallbackChain[2], equals('NotoSansSC'));
      expect(AppTypography.fallbackChain[3], equals('Roboto'));
      expect(AppTypography.fallbackChain[4], equals('sans-serif'));
    });

    test('All static TextStyles contain exact fallbackChain and primary fontFamily Inter', () {
      final staticStyles = <String, TextStyle>{
        'displayLarge': AppTypography.displayLarge,
        'titleLarge': AppTypography.titleLarge,
        'titleMedium': AppTypography.titleMedium,
        'bodyLarge': AppTypography.bodyLarge,
        'bodyMedium': AppTypography.bodyMedium,
        'bodySmall': AppTypography.bodySmall,
      };

      for (final entry in staticStyles.entries) {
        final name = entry.key;
        final style = entry.value;

        expect(
          style.fontFamily,
          equals('Inter'),
          reason: '$name must use Inter as primary fontFamily',
        );
        expect(
          style.fontFamilyFallback,
          equals(expectedChain),
          reason: '$name must include the exact ordered fallback chain',
        );
        expect(
          style.fontFamilyFallback?.length,
          equals(5),
          reason: '$name fallback chain must have 5 entries',
        );
      }
    });
  });

  group('Empirical Challenge 2: AppTypography.forLocale() Multi-Locale Permutations', () {
    test('Handles standard and region-tagged English locales', () {
      final englishLocales = [
        const Locale('en'),
        const Locale('en', 'US'),
        const Locale('en', 'GB'),
        const Locale('en', 'AU'),
        const Locale('en', 'CA'),
      ];

      for (final locale in englishLocales) {
        final data = AppTypography.forLocale(locale);
        expect(data.fontFamily, equals('Inter'), reason: 'Failed on $locale');
        expect(data.fontFamilyFallback, equals(AppTypography.fallbackChain));
        expect(data.displayLarge.fontSize, equals(32.0));
        expect(data.displayLarge.letterSpacing, equals(-0.75));
        expect(data.displayLarge.height, equals(1.25));
        expect(data.bodyMedium.letterSpacing, equals(0.25));
        expect(data.bodyMedium.height, equals(1.5));
      }
    });

    test('Handles standard, region-tagged, and script-tagged Khmer locales', () {
      final khmerLocales = [
        const Locale('km'),
        const Locale('km', 'KH'),
        const Locale.fromSubtags(languageCode: 'km', scriptCode: 'Khmr', countryCode: 'KH'),
      ];

      for (final locale in khmerLocales) {
        final data = AppTypography.forLocale(locale);
        expect(data.fontFamily, equals('KantumruyPro'), reason: 'Failed on $locale');
        expect(data.fontFamilyFallback.first, equals('KantumruyPro'));
        expect(data.fontFamilyFallback.contains('Inter'), isTrue);
        expect(data.fontFamilyFallback.contains('NotoSansSC'), isTrue);
        expect(data.fontFamilyFallback.contains('Roboto'), isTrue);
        expect(data.fontFamilyFallback.contains('sans-serif'), isTrue);
      }
    });

    test('Handles standard, region-tagged, and script-tagged Chinese locales', () {
      final chineseLocales = [
        const Locale('zh'),
        const Locale('zh', 'CN'),
        const Locale('zh', 'TW'),
        const Locale('zh', 'HK'),
        const Locale('zh', 'SG'),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN'),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant', countryCode: 'TW'),
      ];

      for (final locale in chineseLocales) {
        final data = AppTypography.forLocale(locale);
        expect(data.fontFamily, equals('NotoSansSC'), reason: 'Failed on $locale');
        expect(data.fontFamilyFallback.first, equals('NotoSansSC'));
        expect(data.fontFamilyFallback.contains('Inter'), isTrue);
        expect(data.fontFamilyFallback.contains('KantumruyPro'), isTrue);
        expect(data.fontFamilyFallback.contains('Roboto'), isTrue);
        expect(data.fontFamilyFallback.contains('sans-serif'), isTrue);
      }
    });

    test('Handles uppercase and mixed-case language codes robustly', () {
      final uppercaseLocales = [
        const Locale('KM'),
        const Locale('KM', 'KH'),
        const Locale('kM', 'kh'),
        const Locale('ZH'),
        const Locale('ZH', 'CN'),
        const Locale('zH', 'cn'),
        const Locale('EN'),
        const Locale('EN', 'US'),
      ];

      for (final locale in uppercaseLocales) {
        final data = AppTypography.forLocale(locale);
        final lang = locale.languageCode.toLowerCase();
        if (lang == 'km') {
          expect(data.fontFamily, equals('KantumruyPro'), reason: 'Failed for uppercase $locale');
        } else if (lang == 'zh') {
          expect(data.fontFamily, equals('NotoSansSC'), reason: 'Failed for uppercase $locale');
        } else {
          expect(data.fontFamily, equals('Inter'), reason: 'Failed for uppercase $locale');
        }
      }
    });

    test('Falls back safely for unsupported and exotic locales', () {
      final unsupportedLocales = [
        const Locale('fr'),
        const Locale('fr', 'FR'),
        const Locale('ja'),
        const Locale('ja', 'JP'),
        const Locale('es'),
        const Locale('de'),
        const Locale('ar'),
        const Locale('ru'),
        const Locale('ko'),
        const Locale('th'),
        const Locale('pl'),
        const Locale('sv'),
      ];

      for (final locale in unsupportedLocales) {
        final data = AppTypography.forLocale(locale);
        expect(data.fontFamily, equals('Inter'), reason: 'Fallback failed for $locale');
        expect(data.fontFamilyFallback, equals(AppTypography.fallbackChain));
        expect(data.displayLarge.fontSize, equals(32.0));
      }
    });
  });

  group('Empirical Challenge 3: Khmer Script-Specific Typographic Invariants', () {
    final km = AppTypography.forLocale(const Locale('km', 'KH'));
    final styles = <String, TextStyle>{
      'displayLarge': km.displayLarge,
      'titleLarge': km.titleLarge,
      'titleMedium': km.titleMedium,
      'bodyLarge': km.bodyLarge,
      'bodyMedium': km.bodyMedium,
      'bodySmall': km.bodySmall,
    };

    test('Khmer line-height must be strictly >= 1.55 across all styles', () {
      for (final entry in styles.entries) {
        final name = entry.key;
        final style = entry.value;
        expect(
          style.height,
          isNotNull,
          reason: '$name must have explicit line-height',
        );
        expect(
          style.height!,
          greaterThanOrEqualTo(1.55),
          reason: '$name height (${style.height}) must be >= 1.55 to prevent diacritic clipping',
        );
      }
    });

    test('Khmer letterSpacing must be strictly 0.0 across all styles', () {
      for (final entry in styles.entries) {
        final name = entry.key;
        final style = entry.value;
        expect(
          style.letterSpacing,
          equals(0.0),
          reason: '$name letterSpacing must be exactly 0.0 for non-Latin / Khmer script',
        );
      }
    });

    test('Khmer font families in fallback chain are complete and valid', () {
      expect(km.fontFamilyFallback, containsAll(['KantumruyPro', 'Inter', 'NotoSansSC', 'Roboto', 'sans-serif']));
      for (final entry in styles.entries) {
        expect(entry.value.fontFamily, equals('KantumruyPro'));
        expect(entry.value.fontFamilyFallback, equals(km.fontFamilyFallback));
      }
    });
  });

  group('Empirical Challenge 4: Chinese Script-Specific Typographic Invariants', () {
    final zh = AppTypography.forLocale(const Locale('zh', 'CN'));
    final styles = <String, TextStyle>{
      'displayLarge': zh.displayLarge,
      'titleLarge': zh.titleLarge,
      'titleMedium': zh.titleMedium,
      'bodyLarge': zh.bodyLarge,
      'bodyMedium': zh.bodyMedium,
      'bodySmall': zh.bodySmall,
    };

    test('Chinese letterSpacing must be strictly 0.0 across all styles', () {
      for (final entry in styles.entries) {
        final name = entry.key;
        final style = entry.value;
        expect(
          style.letterSpacing,
          equals(0.0),
          reason: '$name letterSpacing must be 0.0 for CJK ideographs',
        );
      }
    });

    test('Chinese line-heights are within standard CJK bounds [1.35, 1.55]', () {
      for (final entry in styles.entries) {
        final name = entry.key;
        final style = entry.value;
        expect(
          style.height,
          inInclusiveRange(1.35, 1.55),
          reason: '$name height (${style.height}) must be between 1.35 and 1.55',
        );
      }
    });
  });

  group('Empirical Challenge 5: toTextTheme() Output Completeness & Consistency', () {
    test('toTextTheme() populates all 6 design system text styles accurately', () {
      final locales = [
        const Locale('en'),
        const Locale('km'),
        const Locale('zh'),
        const Locale('fr'),
      ];

      for (final loc in locales) {
        final data = AppTypography.forLocale(loc);
        final theme = data.toTextTheme();

        expect(theme.displayLarge, equals(data.displayLarge));
        expect(theme.titleLarge, equals(data.titleLarge));
        expect(theme.titleMedium, equals(data.titleMedium));
        expect(theme.bodyLarge, equals(data.bodyLarge));
        expect(theme.bodyMedium, equals(data.bodyMedium));
        expect(theme.bodySmall, equals(data.bodySmall));

        // Font family consistency
        expect(theme.displayLarge?.fontFamily, equals(data.fontFamily));
        expect(theme.bodyMedium?.fontFamily, equals(data.fontFamily));
        expect(theme.bodySmall?.fontFamilyFallback, equals(data.fontFamilyFallback));
      }
    });
  });

  group('Empirical Challenge 6: AppTheme Global Integration', () {
    test('AppTheme.light and AppTheme.dark use configured fallback chains and font families', () {
      final lightTheme = AppTheme.light;
      final darkTheme = AppTheme.dark;

      expect(lightTheme.textTheme.displayLarge?.fontFamily, equals('Inter'));
      expect(lightTheme.textTheme.displayLarge?.fontFamilyFallback, equals(AppTypography.fallbackChain));
      expect(darkTheme.textTheme.displayLarge?.fontFamily, equals('Inter'));
      expect(darkTheme.textTheme.displayLarge?.fontFamilyFallback, equals(AppTypography.fallbackChain));

      expect(lightTheme.textTheme.bodyMedium?.fontFamily, equals('Inter'));
      expect(darkTheme.textTheme.bodyMedium?.fontFamily, equals('Inter'));
    });
  });
}
