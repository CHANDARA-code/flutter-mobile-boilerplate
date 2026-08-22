import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/design_system.dart';
import '../../helpers/design_system_test_helpers.dart';

/// Subclass of ThemeExtension<AppThemeExtension> that is NOT AppThemeExtension to test type check in lerp.
class _OtherSubclassExtension extends ThemeExtension<AppThemeExtension> {
  const _OtherSubclassExtension();

  @override
  _OtherSubclassExtension copyWith() => const _OtherSubclassExtension();

  @override
  _OtherSubclassExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) => this;
}

void main() {
  group('Adversarial Stress Test: AppThemeExtension', () {
    test('lerp with other == null returns this for all t values', () {
      final light = AppThemeExtension.light();
      final dark = AppThemeExtension.dark();

      for (final t in [-1.0, -0.5, 0.0, 0.25, 0.5, 0.75, 1.0, 1.5, 2.0]) {
        final resultLight = light.lerp(null, t);
        expect(identical(resultLight, light) || resultLight == light, isTrue);
        expect(resultLight.cardBackground, light.cardBackground);
        expect(resultLight.primary, light.primary);

        final resultDark = dark.lerp(null, t);
        expect(identical(resultDark, dark) || resultDark == dark, isTrue);
        expect(resultDark.cardBackground, dark.cardBackground);
        expect(resultDark.primary, dark.primary);
      }
    });

    test('lerp with mismatched ThemeExtension type returns this gracefully', () {
      final light = AppThemeExtension.light();
      const nonAppThemeExtension = _OtherSubclassExtension();

      final result = light.lerp(nonAppThemeExtension, 0.5);
      expect(identical(result, light) || result == light, isTrue);
      expect(result.cardBackground, light.cardBackground);
      expect(result.primary, light.primary);
    });

    test('lerp at exact boundaries t=0.0 and t=1.0 matches exact source and target', () {
      final light = AppThemeExtension.light();
      final dark = AppThemeExtension.dark();

      final atZero = light.lerp(dark, 0.0);
      expect(atZero.cardBackground, light.cardBackground);
      expect(atZero.cardBorder, light.cardBorder);
      expect(atZero.subtleText, light.subtleText);
      expect(atZero.inputBackground, light.inputBackground);
      expect(atZero.inputBorder, light.inputBorder);
      expect(atZero.badgeBackground, light.badgeBackground);
      expect(atZero.badgeText, light.badgeText);
      expect(atZero.surface, light.surface);
      expect(atZero.text, light.text);
      expect(atZero.primary, light.primary);
      expect(atZero.disabled, light.disabled);

      final atOne = light.lerp(dark, 1.0);
      expect(atOne.cardBackground, dark.cardBackground);
      expect(atOne.cardBorder, dark.cardBorder);
      expect(atOne.subtleText, dark.subtleText);
      expect(atOne.inputBackground, dark.inputBackground);
      expect(atOne.inputBorder, dark.inputBorder);
      expect(atOne.badgeBackground, dark.badgeBackground);
      expect(atOne.badgeText, dark.badgeText);
      expect(atOne.surface, dark.surface);
      expect(atOne.text, dark.text);
      expect(atOne.primary, dark.primary);
      expect(atOne.disabled, dark.disabled);
    });

    test('lerp with out-of-range t (<0.0 and >1.0) produces non-null valid colors without throwing', () {
      final light = AppThemeExtension.light();
      final dark = AppThemeExtension.dark();

      for (final t in [-2.0, -0.5, 1.5, 3.0]) {
        expect(() => light.lerp(dark, t), returnsNormally);
        final interpolated = light.lerp(dark, t);
        expect(interpolated.cardBackground, isNotNull);
        expect(interpolated.primary, isNotNull);
        expect(interpolated.surface, isNotNull);
        expect(interpolated.text, isNotNull);
      }
    });

    test('copyWith with zero arguments returns equivalent extension', () {
      final light = AppThemeExtension.light();
      final copied = light.copyWith();

      expect(copied.cardBackground, light.cardBackground);
      expect(copied.cardBorder, light.cardBorder);
      expect(copied.subtleText, light.subtleText);
      expect(copied.inputBackground, light.inputBackground);
      expect(copied.inputBorder, light.inputBorder);
      expect(copied.badgeBackground, light.badgeBackground);
      expect(copied.badgeText, light.badgeText);
      expect(copied.surface, light.surface);
      expect(copied.text, light.text);
      expect(copied.primary, light.primary);
      expect(copied.disabled, light.disabled);
    });

    test('copyWith independently updates each individual property', () {
      final base = AppThemeExtension.light();
      const custom = Color(0xFF123456);

      expect(base.copyWith(cardBackground: custom).cardBackground, custom);
      expect(base.copyWith(cardBorder: custom).cardBorder, custom);
      expect(base.copyWith(subtleText: custom).subtleText, custom);
      expect(base.copyWith(inputBackground: custom).inputBackground, custom);
      expect(base.copyWith(inputBorder: custom).inputBorder, custom);
      expect(base.copyWith(badgeBackground: custom).badgeBackground, custom);
      expect(base.copyWith(badgeText: custom).badgeText, custom);
      expect(base.copyWith(surface: custom).surface, custom);
      expect(base.copyWith(text: custom).text, custom);
      expect(base.copyWith(primary: custom).primary, custom);
      expect(base.copyWith(disabled: custom).disabled, custom);
    });

    testWidgets('context.appTheme gracefully falls back to AppThemeExtension.light() when extension is missing', (tester) async {
      late AppThemeExtension resolvedTheme;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(), // No AppThemeExtension attached
          home: Builder(
            builder: (context) {
              resolvedTheme = context.appTheme;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(resolvedTheme.cardBackground, AppColors.white);
      expect(resolvedTheme.text, AppColors.gray900);
      expect(resolvedTheme.primary, AppColors.primary600);
    });
  });

  group('Adversarial Stress Test: Breakpoints & ResponsiveLayout', () {
    testWidgets('Responsive helper static methods at boundary conditions', (tester) async {
      // Helper function to test boundary widths
      Future<void> testWidth({
        required double width,
        required bool expectedMobile,
        required bool expectedTablet,
        required bool expectedDesktop,
      }) async {
        late bool isMob;
        late bool isTab;
        late bool isDesk;

        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                isMob = ResponsiveLayout.isMobile(context);
                isTab = ResponsiveLayout.isTablet(context);
                isDesk = ResponsiveLayout.isDesktop(context);
                return const SizedBox();
              },
            ),
          ),
        );

        expect(isMob, expectedMobile, reason: 'isMobile at width $width');
        expect(isTab, expectedTablet, reason: 'isTablet at width $width');
        expect(isDesk, expectedDesktop, reason: 'isDesktop at width $width');
      }

      // Exact boundaries
      await testWidth(width: 0.0, expectedMobile: true, expectedTablet: false, expectedDesktop: false);
      await testWidth(width: 320.0, expectedMobile: true, expectedTablet: false, expectedDesktop: false);
      await testWidth(width: 767.99, expectedMobile: true, expectedTablet: false, expectedDesktop: false);
      await testWidth(width: 768.0, expectedMobile: false, expectedTablet: true, expectedDesktop: false);
      await testWidth(width: 768.01, expectedMobile: false, expectedTablet: true, expectedDesktop: false);
      await testWidth(width: 1024.0, expectedMobile: false, expectedTablet: true, expectedDesktop: false);
      await testWidth(width: 1199.99, expectedMobile: false, expectedTablet: true, expectedDesktop: false);
      await testWidth(width: 1200.0, expectedMobile: false, expectedTablet: false, expectedDesktop: true);
      await testWidth(width: 1200.01, expectedMobile: false, expectedTablet: false, expectedDesktop: true);
      await testWidth(width: 3840.0, expectedMobile: false, expectedTablet: false, expectedDesktop: true);
    });

    testWidgets('ResponsiveLayout fallback to mobile when tablet and desktop are null', (tester) async {
      const widget = ResponsiveLayout(
        mobile: Text('Only Mobile'),
      );

      // On Mobile
      await tester.pumpDesignSystemWidget(widget, surfaceSize: const Size(400, 800));
      expect(find.text('Only Mobile'), findsOneWidget);

      // On Tablet
      await tester.pumpDesignSystemWidget(widget, surfaceSize: const Size(800, 800));
      expect(find.text('Only Mobile'), findsOneWidget);

      // On Desktop
      await tester.pumpDesignSystemWidget(widget, surfaceSize: const Size(1400, 800));
      expect(find.text('Only Mobile'), findsOneWidget);
    });

    testWidgets('ResponsiveLayout fallback to mobile when tablet is null but desktop is provided', (tester) async {
      const widget = ResponsiveLayout(
        mobile: Text('Fallback Mobile'),
        desktop: Text('Direct Desktop'),
      );

      // On Tablet size (800) -> should fall back to mobile
      await tester.pumpDesignSystemWidget(widget, surfaceSize: const Size(800, 800));
      expect(find.text('Fallback Mobile'), findsOneWidget);
      expect(find.text('Direct Desktop'), findsNothing);

      // On Desktop size (1300) -> renders desktop
      await tester.pumpDesignSystemWidget(widget, surfaceSize: const Size(1300, 800));
      expect(find.text('Direct Desktop'), findsOneWidget);
      expect(find.text('Fallback Mobile'), findsNothing);
    });

    testWidgets('ResponsiveLayout dynamic re-render on continuous viewport resize', (tester) async {
      const widget = ResponsiveLayout(
        mobile: Text('State Mobile'),
        tablet: Text('State Tablet'),
        desktop: Text('State Desktop'),
      );

      // 1. Mobile Viewport
      await tester.pumpDesignSystemWidget(widget, surfaceSize: const Size(500, 800));
      expect(find.text('State Mobile'), findsOneWidget);
      expect(find.text('State Tablet'), findsNothing);
      expect(find.text('State Desktop'), findsNothing);

      // 2. Resize to Tablet in-place
      tester.view.physicalSize = const Size(900, 800);
      await tester.pump();
      expect(find.text('State Tablet'), findsOneWidget);
      expect(find.text('State Mobile'), findsNothing);
      expect(find.text('State Desktop'), findsNothing);

      // 3. Resize to Desktop in-place
      tester.view.physicalSize = const Size(1600, 900);
      await tester.pump();
      expect(find.text('State Desktop'), findsOneWidget);
      expect(find.text('State Mobile'), findsNothing);
      expect(find.text('State Tablet'), findsNothing);

      // 4. Resize back to Mobile in-place
      tester.view.physicalSize = const Size(375, 667);
      await tester.pump();
      expect(find.text('State Mobile'), findsOneWidget);
      expect(find.text('State Tablet'), findsNothing);
      expect(find.text('State Desktop'), findsNothing);
    });
  });

  group('Adversarial Stress Test: pumpDesignSystemWidget Viewport Isolation & Teardown', () {
    testWidgets('Test 1: Custom large physicalSize (1920x1080) applies correctly', (tester) async {
      await tester.pumpDesignSystemWidget(
        const Text('Large Screen'),
        surfaceSize: const Size(1920, 1080),
      );

      expect(tester.view.physicalSize, const Size(1920, 1080));
      expect(tester.view.devicePixelRatio, 1.0);
    });

    testWidgets('Test 2: Sequential test without surfaceSize must NOT inherit previous 1920x1080', (tester) async {
      await tester.pumpDesignSystemWidget(
        const Text('Default Screen'),
      );

      // Flutter test default physicalSize is Size(2400.0, 1800.0) or Size(800.0, 600.0) with pixelRatio 3.0 or 1.0.
      // Crucially, it must NOT be Size(1920.0, 1080.0) with devicePixelRatio 1.0 from Test 1!
      expect(tester.view.physicalSize, isNot(const Size(1920, 1080)));
    });

    testWidgets('Test 3: Custom small physicalSize (320x480) applies correctly', (tester) async {
      await tester.pumpDesignSystemWidget(
        const Text('Small Screen'),
        surfaceSize: const Size(320, 480),
      );

      expect(tester.view.physicalSize, const Size(320, 480));
      expect(tester.view.devicePixelRatio, 1.0);
    });

    testWidgets('Test 4: Sequential test without surfaceSize must NOT inherit previous 320x480', (tester) async {
      await tester.pumpDesignSystemWidget(
        const Text('Default Screen Again'),
      );

      expect(tester.view.physicalSize, isNot(const Size(320, 480)));
    });

    testWidgets('wrapInScaffold parameter controls Scaffold wrapping', (tester) async {
      await tester.pumpDesignSystemWidget(
        const Text('No Scaffold'),
        wrapInScaffold: false,
      );
      expect(find.byType(Scaffold), findsNothing);

      await tester.pumpDesignSystemWidget(
        const Text('With Scaffold'),
        wrapInScaffold: true,
      );
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('expectMinTouchTarget passes for >=48x48 and throws for smaller dimensions', (tester) async {
      // 1. Exact 48x48 passes
      await tester.pumpDesignSystemWidget(
        const Center(
          child: SizedBox(
            key: Key('exact_48'),
            width: 48.0,
            height: 48.0,
          ),
        ),
      );
      expect(
        () => tester.expectMinTouchTarget(find.byKey(const Key('exact_48'))),
        returnsNormally,
      );

      // 2. Large 60x60 passes
      await tester.pumpDesignSystemWidget(
        const Center(
          child: SizedBox(
            key: Key('large_60'),
            width: 60.0,
            height: 60.0,
          ),
        ),
      );
      expect(
        () => tester.expectMinTouchTarget(find.byKey(const Key('large_60'))),
        returnsNormally,
      );

      // 3. Width 47.0 < 48.0 throws TestFailure
      await tester.pumpDesignSystemWidget(
        const Center(
          child: SizedBox(
            key: Key('narrow_47'),
            width: 47.0,
            height: 48.0,
          ),
        ),
      );
      expect(
        () => tester.expectMinTouchTarget(find.byKey(const Key('narrow_47'))),
        throwsA(isA<TestFailure>()),
      );

      // 4. Height 47.0 < 48.0 throws TestFailure
      await tester.pumpDesignSystemWidget(
        const Center(
          child: SizedBox(
            key: Key('short_47'),
            width: 48.0,
            height: 47.0,
          ),
        ),
      );
      expect(
        () => tester.expectMinTouchTarget(find.byKey(const Key('short_47'))),
        throwsA(isA<TestFailure>()),
      );
    });

    testWidgets('simulateHover simulates mouse pointer movement and triggers callbacks', (tester) async {
      int enterCount = 0;
      int exitCount = 0;

      await tester.pumpDesignSystemWidget(
        Center(
          child: MouseRegion(
            key: const Key('hover_box'),
            onEnter: (_) => enterCount++,
            onExit: (_) => exitCount++,
            child: const SizedBox(
              width: 100.0,
              height: 100.0,
            ),
          ),
        ),
      );

      expect(enterCount, 0);
      expect(exitCount, 0);

      final gesture = await tester.simulateHover(find.byKey(const Key('hover_box')));
      expect(enterCount, 1);
      expect(exitCount, 0);

      // Move away
      await gesture.moveTo(const Offset(500, 500));
      await tester.pump();
      expect(exitCount, 1);
    });
  });

  group('Adversarial Stress Test: Token Invariants & Design Token Consistency', () {
    test('AppColors alpha channels are 255 except transparent which is 0', () {
      final solidColors = [
        AppColors.primary50,
        AppColors.primary100,
        AppColors.primary200,
        AppColors.primary500,
        AppColors.primary600,
        AppColors.primary700,
        AppColors.primary900,
        AppColors.secondary500,
        AppColors.secondary600,
        AppColors.white,
        AppColors.black,
        AppColors.gray50,
        AppColors.gray100,
        AppColors.gray200,
        AppColors.gray300,
        AppColors.gray400,
        AppColors.gray500,
        AppColors.gray600,
        AppColors.gray700,
        AppColors.gray800,
        AppColors.gray900,
        AppColors.gray950,
        AppColors.success,
        AppColors.successBg,
        AppColors.warning,
        AppColors.warningBg,
        AppColors.error,
        AppColors.errorBg,
        AppColors.info,
        AppColors.infoBg,
        AppColors.ramCacheColor,
        AppColors.diskDbColor,
        AppColors.cloudApiColor,
      ];

      for (final color in solidColors) {
        final alpha = (color.a * 255.0).round();
        expect(alpha, 255, reason: 'Color $color should have alpha 255');
      }

      final transparentAlpha = (AppColors.transparent.a * 255.0).round();
      expect(transparentAlpha, 0, reason: 'AppColors.transparent must have alpha 0');
    });

    test('AppSpacing scale values are strictly positive, finite, and strictly increasing', () {
      const spacingValues = [
        AppSpacing.xxs,
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xxl,
      ];

      for (int i = 0; i < spacingValues.length; i++) {
        expect(spacingValues[i].isFinite, isTrue);
        expect(spacingValues[i], greaterThan(0.0));
        if (i > 0) {
          expect(
            spacingValues[i],
            greaterThan(spacingValues[i - 1]),
            reason: 'Spacing index $i (${spacingValues[i]}) should be greater than ${spacingValues[i - 1]}',
          );
        }
      }
    });

    test('AppRadius scale values are strictly positive, finite, and strictly increasing', () {
      const radiusValues = [
        AppRadius.sm,
        AppRadius.md,
        AppRadius.lg,
        AppRadius.xl,
        AppRadius.full,
      ];

      for (int i = 0; i < radiusValues.length; i++) {
        expect(radiusValues[i].isFinite, isTrue);
        expect(radiusValues[i], greaterThan(0.0));
        if (i > 0) {
          expect(
            radiusValues[i],
            greaterThan(radiusValues[i - 1]),
            reason: 'Radius index $i (${radiusValues[i]}) should be greater than ${radiusValues[i - 1]}',
          );
        }
      }
    });

    test('AppTypography styles have valid fontSize, fontWeight, and height', () {
      final styles = [
        AppTypography.displayLarge,
        AppTypography.titleLarge,
        AppTypography.titleMedium,
        AppTypography.bodyLarge,
        AppTypography.bodyMedium,
        AppTypography.bodySmall,
      ];

      for (final style in styles) {
        expect(style.fontSize, isNotNull);
        expect(style.fontSize, greaterThan(0.0));
        expect(style.fontWeight, isNotNull);
        expect(style.height, isNotNull);
        expect(style.height, greaterThan(0.0));
      }
    });

    test('AppShadows elevation lists have increasing blur radii', () {
      expect(AppShadows.sm.first.blurRadius, lessThan(AppShadows.md.first.blurRadius));
      expect(AppShadows.md.first.blurRadius, lessThan(AppShadows.lg.first.blurRadius));
      expect(AppShadows.lg.first.blurRadius, lessThan(AppShadows.xl.first.blurRadius));
    });
  });
}
