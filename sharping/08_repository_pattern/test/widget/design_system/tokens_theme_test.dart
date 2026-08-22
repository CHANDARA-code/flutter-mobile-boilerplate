import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/design_system.dart';
import '../../helpers/design_system_test_helpers.dart';

void main() {
  group('Milestone 1 Design Tokens Tests', () {
    test('AppColors contains valid color palette and neutrals', () {
      // Primary scale
      expect(AppColors.primary50, const Color(0xFFEEF2FF));
      expect(AppColors.primary100, const Color(0xFFE0E7FF));
      expect(AppColors.primary200, const Color(0xFFC7D2FE));
      expect(AppColors.primary500, const Color(0xFF6366F1));
      expect(AppColors.primary600, const Color(0xFF4F46E5));
      expect(AppColors.primary700, const Color(0xFF4338CA));
      expect(AppColors.primary900, const Color(0xFF312E81));

      // Secondary scale
      expect(AppColors.secondary500, const Color(0xFF14B8A6));
      expect(AppColors.secondary600, const Color(0xFF0D9488));

      // Neutrals
      expect(AppColors.white, const Color(0xFFFFFFFF));
      expect(AppColors.black, const Color(0xFF000000));
      expect(AppColors.transparent, const Color(0x00000000));
      expect(AppColors.gray50, const Color(0xFFF9FAFB));
      expect(AppColors.gray100, const Color(0xFFF3F4F6));
      expect(AppColors.gray200, const Color(0xFFE5E7EB));
      expect(AppColors.gray300, const Color(0xFFD1D5DB));
      expect(AppColors.gray400, const Color(0xFF9CA3AF));
      expect(AppColors.gray500, const Color(0xFF6B7280));
      expect(AppColors.gray600, const Color(0xFF4B5563));
      expect(AppColors.gray700, const Color(0xFF374151));
      expect(AppColors.gray800, const Color(0xFF1F2937));
      expect(AppColors.gray900, const Color(0xFF111827));
      expect(AppColors.gray950, const Color(0xFF030712));

      // Semantic status
      expect(AppColors.success, const Color(0xFF10B981));
      expect(AppColors.successBg, const Color(0xFFECFDF5));
      expect(AppColors.warning, const Color(0xFFF59E0B));
      expect(AppColors.warningBg, const Color(0xFFFFFBEB));
      expect(AppColors.error, const Color(0xFFEF4444));
      expect(AppColors.errorBg, const Color(0xFFFEF2F2));
      expect(AppColors.info, const Color(0xFF3B82F6));
      expect(AppColors.infoBg, const Color(0xFFEFF6FF));

      // Cache attribution
      expect(AppColors.ramCacheColor, const Color(0xFFD97706));
      expect(AppColors.diskDbColor, const Color(0xFF7C3AED));
      expect(AppColors.cloudApiColor, const Color(0xFF2563EB));
    });

    test('AppTypography defines expected text styles', () {
      expect(AppTypography.displayLarge.fontSize, 32.0);
      expect(AppTypography.displayLarge.fontWeight, FontWeight.w800);

      expect(AppTypography.titleLarge.fontSize, 20.0);
      expect(AppTypography.titleLarge.fontWeight, FontWeight.w600);

      expect(AppTypography.titleMedium.fontSize, 16.0);
      expect(AppTypography.titleMedium.fontWeight, FontWeight.w600);

      expect(AppTypography.bodyLarge.fontSize, 16.0);
      expect(AppTypography.bodyLarge.fontWeight, FontWeight.w400);

      expect(AppTypography.bodyMedium.fontSize, 14.0);
      expect(AppTypography.bodyMedium.fontWeight, FontWeight.w400);

      expect(AppTypography.bodySmall.fontSize, 12.0);
      expect(AppTypography.bodySmall.fontWeight, FontWeight.w400);
    });

    test('AppSpacing provides consistent spacing and edge insets', () {
      expect(AppSpacing.xxs, 2.0);
      expect(AppSpacing.xs, 4.0);
      expect(AppSpacing.sm, 8.0);
      expect(AppSpacing.md, 12.0);
      expect(AppSpacing.lg, 16.0);
      expect(AppSpacing.xl, 24.0);
      expect(AppSpacing.xxl, 32.0);

      expect(AppSpacing.paddingXxs, const EdgeInsets.all(2.0));
      expect(AppSpacing.paddingXs, const EdgeInsets.all(4.0));
      expect(AppSpacing.paddingSm, const EdgeInsets.all(8.0));
      expect(AppSpacing.paddingMd, const EdgeInsets.all(12.0));
      expect(AppSpacing.paddingLg, const EdgeInsets.all(16.0));
      expect(AppSpacing.paddingXl, const EdgeInsets.all(24.0));
      expect(AppSpacing.paddingXxl, const EdgeInsets.all(32.0));

      expect(AppSpacing.horizontalXs, const EdgeInsets.symmetric(horizontal: 4.0));
      expect(AppSpacing.horizontalSm, const EdgeInsets.symmetric(horizontal: 8.0));
      expect(AppSpacing.horizontalMd, const EdgeInsets.symmetric(horizontal: 12.0));
      expect(AppSpacing.horizontalLg, const EdgeInsets.symmetric(horizontal: 16.0));
      expect(AppSpacing.horizontalXl, const EdgeInsets.symmetric(horizontal: 24.0));

      expect(AppSpacing.verticalXs, const EdgeInsets.symmetric(vertical: 4.0));
      expect(AppSpacing.verticalSm, const EdgeInsets.symmetric(vertical: 8.0));
      expect(AppSpacing.verticalMd, const EdgeInsets.symmetric(vertical: 12.0));
      expect(AppSpacing.verticalLg, const EdgeInsets.symmetric(vertical: 16.0));
      expect(AppSpacing.verticalXl, const EdgeInsets.symmetric(vertical: 24.0));
    });

    test('AppRadius provides corner radius constants and border radius objects', () {
      expect(AppRadius.sm, 6.0);
      expect(AppRadius.md, 10.0);
      expect(AppRadius.lg, 16.0);
      expect(AppRadius.xl, 24.0);
      expect(AppRadius.full, 9999.0);

      expect(AppRadius.radiusSm, const BorderRadius.all(Radius.circular(6.0)));
      expect(AppRadius.radiusMd, const BorderRadius.all(Radius.circular(10.0)));
      expect(AppRadius.radiusLg, const BorderRadius.all(Radius.circular(16.0)));
      expect(AppRadius.radiusXl, const BorderRadius.all(Radius.circular(24.0)));
      expect(AppRadius.radiusFull, const BorderRadius.all(Radius.circular(9999.0)));
    });

    test('AppShadows defines shadow elevation lists', () {
      expect(AppShadows.sm, isNotEmpty);
      expect(AppShadows.md, isNotEmpty);
      expect(AppShadows.lg, isNotEmpty);
      expect(AppShadows.xl, isNotEmpty);

      expect(AppShadows.sm.first.blurRadius, 2.0);
      expect(AppShadows.md.first.blurRadius, 6.0);
      expect(AppShadows.lg.first.blurRadius, 15.0);
      expect(AppShadows.xl.first.blurRadius, 25.0);
    });

    test('AppBreakpoints defines correct responsive thresholds', () {
      expect(AppBreakpoints.mobileMax, 768.0);
      expect(AppBreakpoints.tabletMax, 1200.0);
    });
  });

  group('AppThemeExtension & Theming Tests', () {
    test('AppThemeExtension.light contains correct defaults', () {
      final light = AppThemeExtension.light();
      expect(light.cardBackground, AppColors.white);
      expect(light.cardBorder, AppColors.gray200);
      expect(light.subtleText, AppColors.gray500);
      expect(light.inputBackground, AppColors.gray50);
      expect(light.inputBorder, AppColors.gray300);
      expect(light.badgeBackground, AppColors.gray100);
      expect(light.badgeText, AppColors.gray700);
      expect(light.surface, AppColors.white);
      expect(light.text, AppColors.gray900);
      expect(light.primary, AppColors.primary600);
      expect(light.disabled, AppColors.gray400);
    });

    test('AppThemeExtension.dark contains correct defaults', () {
      final dark = AppThemeExtension.dark();
      expect(dark.cardBackground, AppColors.gray900);
      expect(dark.cardBorder, AppColors.gray800);
      expect(dark.subtleText, AppColors.gray400);
      expect(dark.inputBackground, AppColors.gray800);
      expect(dark.inputBorder, AppColors.gray700);
      expect(dark.badgeBackground, AppColors.gray800);
      expect(dark.badgeText, AppColors.gray200);
      expect(dark.surface, AppColors.gray900);
      expect(dark.text, AppColors.gray100);
      expect(dark.primary, AppColors.primary500);
      expect(dark.disabled, AppColors.gray600);
    });

    test('AppThemeExtension.copyWith updates specified fields only', () {
      final light = AppThemeExtension.light();
      final updated = light.copyWith(
        cardBackground: Colors.red,
        primary: Colors.blue,
        disabled: Colors.grey,
      );

      expect(updated.cardBackground, Colors.red);
      expect(updated.primary, Colors.blue);
      expect(updated.disabled, Colors.grey);
      expect(updated.cardBorder, light.cardBorder);
      expect(updated.surface, light.surface);
      expect(updated.text, light.text);
    });

    test('AppThemeExtension.lerp interpolates all 11 colors cleanly', () {
      final light = AppThemeExtension.light();
      final dark = AppThemeExtension.dark();

      final mid = light.lerp(dark, 0.5);
      expect(mid.cardBackground, Color.lerp(light.cardBackground, dark.cardBackground, 0.5));
      expect(mid.cardBorder, Color.lerp(light.cardBorder, dark.cardBorder, 0.5));
      expect(mid.subtleText, Color.lerp(light.subtleText, dark.subtleText, 0.5));
      expect(mid.inputBackground, Color.lerp(inputBackground(light), inputBackground(dark), 0.5));
      expect(mid.inputBorder, Color.lerp(inputBorder(light), inputBorder(dark), 0.5));
      expect(mid.badgeBackground, Color.lerp(badgeBackground(light), badgeBackground(dark), 0.5));
      expect(mid.badgeText, Color.lerp(light.badgeText, dark.badgeText, 0.5));
      expect(mid.surface, Color.lerp(light.surface, dark.surface, 0.5));
      expect(mid.text, Color.lerp(light.text, dark.text, 0.5));
      expect(mid.primary, Color.lerp(light.primary, dark.primary, 0.5));
      expect(mid.disabled, Color.lerp(light.disabled, dark.disabled, 0.5));

      // Check boundary conditions
      expect(light.lerp(dark, 0.0).cardBackground, light.cardBackground);
      expect(light.lerp(dark, 1.0).cardBackground, dark.cardBackground);
      expect(light.lerp(null, 0.5), equals(light));
    });

    test('AppTheme builds ThemeData with extensions attached', () {
      final lightTheme = AppTheme.light;
      expect(lightTheme.brightness, Brightness.light);
      expect(lightTheme.extension<AppThemeExtension>(), isNotNull);
      expect(lightTheme.scaffoldBackgroundColor, AppColors.gray50);

      final darkTheme = AppTheme.dark;
      expect(darkTheme.brightness, Brightness.dark);
      expect(darkTheme.extension<AppThemeExtension>(), isNotNull);
      expect(darkTheme.scaffoldBackgroundColor, AppColors.gray950);
    });
  });

  group('Design System Test Harness & Context Extension Tests', () {
    testWidgets('BuildContext.appTheme resolves correctly in light mode', (tester) async {
      late AppThemeExtension resolvedTheme;

      await tester.pumpDesignSystemWidget(
        Builder(
          builder: (context) {
            resolvedTheme = context.appTheme;
            return ColoredBox(
              color: resolvedTheme.cardBackground,
              child: Text('Light Mode Test', style: TextStyle(color: resolvedTheme.text)),
            );
          },
        ),
        themeMode: ThemeMode.light,
      );

      expect(resolvedTheme.cardBackground, AppColors.white);
      expect(resolvedTheme.text, AppColors.gray900);
      expect(find.text('Light Mode Test'), findsOneWidget);
    });

    testWidgets('BuildContext.appTheme resolves correctly in dark mode', (tester) async {
      late AppThemeExtension resolvedTheme;

      await tester.pumpDesignSystemWidget(
        Builder(
          builder: (context) {
            resolvedTheme = context.appTheme;
            return ColoredBox(
              color: resolvedTheme.cardBackground,
              child: Text('Dark Mode Test', style: TextStyle(color: resolvedTheme.text)),
            );
          },
        ),
        themeMode: ThemeMode.dark,
      );

      expect(resolvedTheme.cardBackground, AppColors.gray900);
      expect(resolvedTheme.text, AppColors.gray100);
      expect(find.text('Dark Mode Test'), findsOneWidget);
    });

    testWidgets('TestBreakpoints & ResponsiveLayout render responsive views correctly', (tester) async {
      const widget = ResponsiveLayout(
        mobile: Text('Mobile Content'),
        tablet: Text('Tablet Content'),
        desktop: Text('Desktop Content'),
      );

      // Mobile Viewport
      await tester.pumpDesignSystemWidget(
        widget,
        surfaceSize: TestBreakpoints.mobile,
      );
      expect(find.text('Mobile Content'), findsOneWidget);
      expect(find.text('Tablet Content'), findsNothing);
      expect(find.text('Desktop Content'), findsNothing);

      // Tablet Viewport
      await tester.pumpDesignSystemWidget(
        widget,
        surfaceSize: TestBreakpoints.tablet,
      );
      expect(find.text('Tablet Content'), findsOneWidget);
      expect(find.text('Mobile Content'), findsNothing);
      expect(find.text('Desktop Content'), findsNothing);

      // Desktop Viewport
      await tester.pumpDesignSystemWidget(
        widget,
        surfaceSize: TestBreakpoints.desktop,
      );
      expect(find.text('Desktop Content'), findsOneWidget);
      expect(find.text('Mobile Content'), findsNothing);
      expect(find.text('Tablet Content'), findsNothing);
    });

    testWidgets('simulateHover and expectMinTouchTarget work accurately', (tester) async {
      bool isHovered = false;

      await tester.pumpDesignSystemWidget(
        Center(
          child: MouseRegion(
            onEnter: (_) => isHovered = true,
            onExit: (_) => isHovered = false,
            child: SizedBox(
              width: 50.0,
              height: 50.0,
              child: ElevatedButton(
                key: const Key('target_button'),
                onPressed: () {},
                child: const Text('Target'),
              ),
            ),
          ),
        ),
      );

      final finder = find.byKey(const Key('target_button'));
      tester.expectMinTouchTarget(finder, minWidth: 48.0, minHeight: 48.0);

      expect(isHovered, isFalse);
      await tester.simulateHover(finder);
      expect(isHovered, isTrue);
    });
  });
}

Color badgeBackground(AppThemeExtension theme) => theme.badgeBackground;
Color inputBackground(AppThemeExtension theme) => theme.inputBackground;
Color inputBorder(AppThemeExtension theme) => theme.inputBorder;
