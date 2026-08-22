import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme_extension.dart';

void main() {
  group('AppThemeExtension Unit Tests', () {
    test('light preset provides valid colors', () {
      final light = AppThemeExtension.light();
      expect(light.cardBackground, isNotNull);
      expect(light.cardBorder, isNotNull);
      expect(light.subtleText, isNotNull);
      expect(light.inputBackground, isNotNull);
      expect(light.badgeBackground, isNotNull);
    });

    test('dark preset provides valid dark surface colors', () {
      final dark = AppThemeExtension.dark();
      expect(dark.cardBackground, isNotNull);
      expect(dark.cardBorder, isNotNull);
      expect(dark.subtleText, isNotNull);
    });

    test('copyWith updates specified properties', () {
      final light = AppThemeExtension.light();
      final updated = light.copyWith(cardBackground: Colors.amber);

      expect(updated.cardBackground, equals(Colors.amber));
      expect(updated.cardBorder, equals(light.cardBorder));
    });

    test('lerp interpolates between light and dark themes smoothly', () {
      final light = AppThemeExtension.light();
      final dark = AppThemeExtension.dark();

      final mid = light.lerp(dark, 0.5);

      expect(mid.cardBackground, equals(Color.lerp(light.cardBackground, dark.cardBackground, 0.5)));
      expect(mid.cardBorder, equals(Color.lerp(light.cardBorder, dark.cardBorder, 0.5)));
    });
  });
}
