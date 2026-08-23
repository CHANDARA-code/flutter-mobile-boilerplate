import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/app.dart';
import 'package:repository_pattern/core/design_system/tokens/app_text_scaler.dart';
import 'package:repository_pattern/core/design_system/tokens/app_typography.dart';
import 'package:repository_pattern/core/extensions/context_extensions.dart';

void main() {
  group('Adversarial Challenge 1: AppTextScaler Extreme Underflow, Overflow, NaN & Boundary Clamping', () {
    test('AppTextScaler.clampScale handles extreme negative, zero, and near-zero underflow', () {
      final underflowCases = <double>[
        -1e9,
        -1000.0,
        -100.0,
        -1.0,
        -0.5,
        -0.01,
        -0.0,
        0.0,
        0.0000001,
        0.001,
        0.01,
        0.1,
        0.5,
        0.84,
        0.8499999999,
        double.negativeInfinity,
      ];

      for (final scale in underflowCases) {
        final clamped = AppTextScaler.clampScale(scale);
        expect(
          clamped,
          equals(AppTextScaler.minScaleFactor),
          reason: 'clampScale($scale) must be clamped to minScaleFactor (${AppTextScaler.minScaleFactor})',
        );
      }
    });

    test('AppTextScaler.clampScale handles exact boundary and interior pass-through values', () {
      final interiorCases = <double, double>{
        0.85: 0.85,
        0.8500000001: 0.8500000001,
        0.90: 0.90,
        1.0: 1.0,
        1.15: 1.15,
        1.25: 1.25,
        1.3999999999: 1.3999999999,
        1.40: 1.40,
      };

      for (final entry in interiorCases.entries) {
        final clamped = AppTextScaler.clampScale(entry.key);
        expect(
          clamped,
          closeTo(entry.value, 1e-6),
          reason: 'clampScale(${entry.key}) must preserve interior value ${entry.value}',
        );
      }
    });

    test('AppTextScaler.clampScale handles overflow and extreme positive values', () {
      final overflowCases = <double>[
        1.400000001,
        1.41,
        1.50,
        2.0,
        5.0,
        10.0,
        100.0,
        1000.0,
        1e9,
        double.infinity,
      ];

      for (final scale in overflowCases) {
        final clamped = AppTextScaler.clampScale(scale);
        expect(
          clamped,
          equals(AppTextScaler.maxScaleFactor),
          reason: 'clampScale($scale) must be clamped to maxScaleFactor (${AppTextScaler.maxScaleFactor})',
        );
      }
    });

    test('AppTextScaler.clamp(TextScaler) scales correctly across adversarial input range', () {
      final testScalers = <double, double>{
        0.0: 0.85,
        0.00001: 0.85,
        0.01: 0.85,
        0.50: 0.85,
        0.8499: 0.85,
        0.85: 0.85,
        0.90: 0.90,
        1.0: 1.0,
        1.10: 1.10,
        1.30: 1.30,
        1.40: 1.40,
        1.401: 1.40,
        2.0: 1.40,
        10.0: 1.40,
        100.0: 1.40,
        1000.0: 1.40,
      };

      for (final entry in testScalers.entries) {
        final baseScaler = TextScaler.linear(entry.key);
        final clampedScaler = AppTextScaler.clamp(baseScaler);

        // Test scaling at 1.0pt
        expect(
          clampedScaler.scale(1.0),
          closeTo(entry.value, 1e-4),
          reason: 'Clamped TextScaler.linear(${entry.key}).scale(1.0) must equal ${entry.value}',
        );

        // Test scaling at 16.0pt
        expect(
          clampedScaler.scale(16.0),
          closeTo(16.0 * entry.value, 1e-3),
          reason: 'Clamped TextScaler.linear(${entry.key}).scale(16.0) must equal ${16.0 * entry.value}',
        );

        // Test scaling at 32.0pt
        expect(
          clampedScaler.scale(32.0),
          closeTo(32.0 * entry.value, 1e-3),
          reason: 'Clamped TextScaler.linear(${entry.key}).scale(32.0) must equal ${32.0 * entry.value}',
        );
      }
    });

    testWidgets('AppTextScaler.scaleFactorOf and context.textScaleFactor equivalence under extreme media queries', (tester) async {
      final adversarialScales = [0.0, 0.01, 0.2, 0.84, 0.85, 1.0, 1.25, 1.40, 1.41, 3.0, 10.0];

      for (final scale in adversarialScales) {
        double? directScale;
        double? extensionScale;

        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Builder(
              builder: (context) {
                directScale = AppTextScaler.scaleFactorOf(context);
                extensionScale = context.textScaleFactor;
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        final expected = scale.clamp(AppTextScaler.minScaleFactor, AppTextScaler.maxScaleFactor);
        expect(directScale, closeTo(expected, 1e-4), reason: 'direct scale for input $scale');
        expect(extensionScale, closeTo(expected, 1e-4), reason: 'extension scale for input $scale');
        expect(directScale, equals(extensionScale));
      }
    });

    testWidgets('RepositoryApp root builder clamps incoming extreme text scaling', (tester) async {
      final rootScales = [0.0, 0.1, 0.5, 0.85, 1.0, 1.40, 2.5, 8.0];

      for (final rootScale in rootScales) {
        double? ambientScale;

        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(rootScale)),
            child: RepositoryApp(
              home: Builder(
                builder: (context) {
                  ambientScale = MediaQuery.textScalerOf(context).scale(1.0);
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final expected = rootScale.clamp(AppTextScaler.minScaleFactor, AppTextScaler.maxScaleFactor);
        expect(
          ambientScale,
          closeTo(expected, 1e-4),
          reason: 'RepositoryApp root text scaling for device scale $rootScale must be clamped to $expected',
        );
      }
    });
  });

  group('Adversarial Challenge 2: AppTypography Platform & Locale Combinatorial Stress Matrix', () {
    const allPlatforms = TargetPlatform.values; // android, fuchsia, iOS, linux, macOS, windows

    final testLocales = <Locale>[
      // English permutations
      const Locale('en'),
      const Locale('en', 'US'),
      const Locale('en', 'GB'),
      const Locale('en', 'CA'),
      const Locale('en', 'AU'),
      // Khmer permutations
      const Locale('km'),
      const Locale('km', 'KH'),
      const Locale.fromSubtags(languageCode: 'km', scriptCode: 'Khmr', countryCode: 'KH'),
      // Chinese permutations
      const Locale('zh'),
      const Locale('zh', 'CN'),
      const Locale('zh', 'TW'),
      const Locale('zh', 'HK'),
      const Locale('zh', 'SG'),
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN'),
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant', countryCode: 'TW'),
      // Mixed-case / uppercase
      const Locale('KM'),
      const Locale('KM', 'KH'),
      const Locale('kM', 'kh'),
      const Locale('ZH'),
      const Locale('ZH', 'CN'),
      const Locale('zH', 'cn'),
      const Locale('EN'),
      const Locale('EN', 'US'),
      // Fallback / Unsupported / Exotic
      const Locale('fr'),
      const Locale('fr', 'FR'),
      const Locale('de', 'DE'),
      const Locale('ja', 'JP'),
      const Locale('es', 'ES'),
      const Locale('ar', 'AE'),
      const Locale('ru', 'RU'),
      const Locale('ko', 'KR'),
      const Locale('th', 'TH'),
      const Locale('vi', 'VN'),
      const Locale('und'),
      const Locale('xyz'),
      const Locale('qaa'),
    ];

    test('Combinatorial verification across all 6 Platforms x ${testLocales.length} Locales (${6 * testLocales.length} combinations)', () {
      var combinationsTested = 0;

      for (final platform in allPlatforms) {
        for (final locale in testLocales) {
          combinationsTested++;
          final data = AppTypography.forLocale(locale, platform: platform);
          final lang = locale.languageCode.toLowerCase();
          final isAndroid = platform == TargetPlatform.android;

          // 1. Heading font sizes MUST NEVER change regardless of platform or locale
          expect(
            data.displayLarge.fontSize,
            equals(32.0),
            reason: 'displayLarge.fontSize must strictly be 32.0 for $platform x $locale',
          );
          expect(
            data.titleLarge.fontSize,
            equals(20.0),
            reason: 'titleLarge.fontSize must strictly be 20.0 for $platform x $locale',
          );
          expect(
            data.titleMedium.fontSize,
            equals(16.0),
            reason: 'titleMedium.fontSize must strictly be 16.0 for $platform x $locale',
          );

          // 2. Android body nudge: Android must add +1.0sp ONLY to body styles.
          // All other platforms (iOS, macOS, Windows, Linux, Fuchsia) must NEVER add +1.0sp.
          if (isAndroid) {
            expect(
              data.bodyLarge.fontSize,
              equals(17.0),
              reason: 'Android bodyLarge.fontSize must be 17.0 (16.0 + 1.0) for $locale',
            );
            expect(
              data.bodyMedium.fontSize,
              equals(15.0),
              reason: 'Android bodyMedium.fontSize must be 15.0 (14.0 + 1.0) for $locale',
            );
            expect(
              data.bodySmall.fontSize,
              equals(13.0),
              reason: 'Android bodySmall.fontSize must be 13.0 (12.0 + 1.0) for $locale',
            );
          } else {
            expect(
              data.bodyLarge.fontSize,
              equals(16.0),
              reason: 'Non-Android ($platform) bodyLarge.fontSize must remain 16.0 for $locale',
            );
            expect(
              data.bodyMedium.fontSize,
              equals(14.0),
              reason: 'Non-Android ($platform) bodyMedium.fontSize must remain 14.0 for $locale',
            );
            expect(
              data.bodySmall.fontSize,
              equals(12.0),
              reason: 'Non-Android ($platform) bodySmall.fontSize must remain 12.0 for $locale',
            );
          }

          // 3. Khmer script-specific invariants
          if (lang == 'km') {
            expect(data.fontFamily, equals('KantumruyPro'), reason: 'Khmer primary font must be KantumruyPro');
            expect(data.fontFamilyFallback.first, equals('KantumruyPro'));

            final styles = [
              data.displayLarge,
              data.titleLarge,
              data.titleMedium,
              data.bodyLarge,
              data.bodyMedium,
              data.bodySmall,
            ];

            for (final style in styles) {
              expect(
                style.letterSpacing,
                equals(0.0),
                reason: 'Khmer letterSpacing must be 0.0 for all styles under $platform',
              );
              expect(
                style.height,
                isNotNull,
                reason: 'Khmer line-height must not be null',
              );
              expect(
                style.height,
                greaterThanOrEqualTo(1.55),
                reason: 'Khmer line-height (${style.height}) must be >= 1.55 under $platform',
              );
            }
          }
          // 4. Chinese script-specific invariants
          else if (lang == 'zh') {
            expect(data.fontFamily, equals('NotoSansSC'), reason: 'Chinese primary font must be NotoSansSC');
            expect(data.fontFamilyFallback.first, equals('NotoSansSC'));

            final styles = [
              data.displayLarge,
              data.titleLarge,
              data.titleMedium,
              data.bodyLarge,
              data.bodyMedium,
              data.bodySmall,
            ];

            for (final style in styles) {
              expect(
                style.letterSpacing,
                equals(0.0),
                reason: 'Chinese letterSpacing must be 0.0 for all styles under $platform',
              );
              expect(
                style.height,
                isNotNull,
                reason: 'Chinese line-height must not be null',
              );
              expect(
                style.height,
                inInclusiveRange(1.35, 1.55),
                reason: 'Chinese line-height (${style.height}) must be in [1.35, 1.55] under $platform',
              );
            }
          }
          // 5. Default / Latin fallback invariants
          else {
            expect(data.fontFamily, equals('Inter'), reason: 'Fallback primary font must be Inter');
            expect(data.fontFamilyFallback, equals(AppTypography.fallbackChain));
          }

          // 6. toTextTheme() completeness check
          final theme = data.toTextTheme();
          expect(theme.displayLarge, equals(data.displayLarge));
          expect(theme.titleLarge, equals(data.titleLarge));
          expect(theme.titleMedium, equals(data.titleMedium));
          expect(theme.bodyLarge, equals(data.bodyLarge));
          expect(theme.bodyMedium, equals(data.bodyMedium));
          expect(theme.bodySmall, equals(data.bodySmall));
        }
      }

      expect(combinationsTested, equals(allPlatforms.length * testLocales.length));
    });
  });

  group('Adversarial Challenge 3: Platform Resolution Default Fallback Behavior', () {
    test('defaultTargetPlatform override dynamically governs platform font resolution', () {
      for (final platform in TargetPlatform.values) {
        debugDefaultTargetPlatformOverride = platform;
        try {
          final data = AppTypography.forLocale(const Locale('en'));
          if (platform == TargetPlatform.android) {
            expect(data.bodyLarge.fontSize, equals(17.0));
            expect(data.bodyMedium.fontSize, equals(15.0));
            expect(data.bodySmall.fontSize, equals(13.0));
          } else {
            expect(data.bodyLarge.fontSize, equals(16.0));
            expect(data.bodyMedium.fontSize, equals(14.0));
            expect(data.bodySmall.fontSize, equals(12.0));
          }
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      }
    });
  });
}
