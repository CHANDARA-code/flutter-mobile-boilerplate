import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/tokens/app_typography.dart';

void main() {
  group('AppTypography.forLocaleAndPlatform — platform nudge', () {
    const enLocale = Locale('en');
    const kmLocale = Locale('km');
    const zhLocale = Locale('zh');

    // ── iOS: no nudge applied ───────────────────────────────────────────────
    group('iOS (isAndroid: false) — baseline font sizes', () {
      test('EN: body sizes match forLocale baseline', () {
        final ios = AppTypography.forLocaleAndPlatform(enLocale, isAndroid: false);
        final base = AppTypography.forLocale(enLocale);
        expect(ios.bodyLarge.fontSize, base.bodyLarge.fontSize);
        expect(ios.bodyMedium.fontSize, base.bodyMedium.fontSize);
        expect(ios.bodySmall.fontSize, base.bodySmall.fontSize);
      });

      test('KM: line-height 1.55 preserved, no Android nudge', () {
        final ios = AppTypography.forLocaleAndPlatform(kmLocale, isAndroid: false);
        expect(ios.bodyLarge.height, 1.6);
        expect(ios.bodyMedium.height, 1.6);
        expect(ios.bodySmall.height, 1.55);
        // fontSize should be baseline KM body (no nudge)
        expect(ios.bodyLarge.fontSize, 16.0);
        expect(ios.bodyMedium.fontSize, 14.0);
        expect(ios.bodySmall.fontSize, 12.0);
      });

      test('ZH: line-height 1.5 preserved, no nudge', () {
        final ios = AppTypography.forLocaleAndPlatform(zhLocale, isAndroid: false);
        expect(ios.bodyLarge.height, 1.5);
        expect(ios.bodyMedium.height, 1.5);
        expect(ios.bodySmall.height, 1.4);
        expect(ios.bodyLarge.fontSize, 16.0);
      });
    });

    // ── Android: +1sp body nudge ────────────────────────────────────────────
    group('Android (isAndroid: true) — +1sp body nudge', () {
      test('EN: body styles receive +1sp nudge', () {
        final android = AppTypography.forLocaleAndPlatform(enLocale, isAndroid: true);
        expect(android.bodyLarge.fontSize, 16.0 + AppTypography.androidBodyNudge);
        expect(android.bodyMedium.fontSize, 14.0 + AppTypography.androidBodyNudge);
        expect(android.bodySmall.fontSize, 12.0 + AppTypography.androidBodyNudge);
      });

      test('EN: display/title sizes are NOT nudged on Android', () {
        final android = AppTypography.forLocaleAndPlatform(enLocale, isAndroid: true);
        final base = AppTypography.forLocale(enLocale);
        expect(android.displayLarge.fontSize, base.displayLarge.fontSize);
        expect(android.titleLarge.fontSize, base.titleLarge.fontSize);
        expect(android.titleMedium.fontSize, base.titleMedium.fontSize);
      });

      test('KM: line-height 1.55 preserved AND +1sp nudge applied', () {
        final android = AppTypography.forLocaleAndPlatform(kmLocale, isAndroid: true);
        // Line-heights still KM-specific
        expect(android.bodyLarge.height, 1.6);
        expect(android.bodyMedium.height, 1.6);
        // Font sizes get +1sp nudge on top of KM baseline
        expect(android.bodyLarge.fontSize, 16.0 + AppTypography.androidBodyNudge);
        expect(android.bodyMedium.fontSize, 14.0 + AppTypography.androidBodyNudge);
        expect(android.bodySmall.fontSize, 12.0 + AppTypography.androidBodyNudge);
      });

      test('ZH: line-height 1.5 preserved AND +1sp nudge applied', () {
        final android = AppTypography.forLocaleAndPlatform(zhLocale, isAndroid: true);
        expect(android.bodyLarge.height, 1.5);
        expect(android.bodyLarge.fontSize, 16.0 + AppTypography.androidBodyNudge);
      });

      test('androidBodyNudge constant is 1.0sp', () {
        expect(AppTypography.androidBodyNudge, 1.0);
      });
    });

    // ── Symmetry: forLocaleAndPlatform(iOS) == forLocale ────────────────────
    group('Symmetry', () {
      test('forLocaleAndPlatform(en, iOS) equals forLocale(en)', () {
        final viaFactory = AppTypography.forLocaleAndPlatform(enLocale, isAndroid: false);
        final viaLocale = AppTypography.forLocale(enLocale);
        expect(viaFactory.bodyLarge.fontSize, viaLocale.bodyLarge.fontSize);
        expect(viaFactory.displayLarge.fontSize, viaLocale.displayLarge.fontSize);
        expect(viaFactory.fontFamily, viaLocale.fontFamily);
      });
    });
  });
}
