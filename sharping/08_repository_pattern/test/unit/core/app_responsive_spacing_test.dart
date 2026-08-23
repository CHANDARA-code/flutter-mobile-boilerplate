import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/responsive/responsive_layout.dart';
import 'package:repository_pattern/core/extensions/context_extensions.dart';

void main() {
  group('ResponsiveSpacing Constants & Presets', () {
    test('ResponsiveSpacing.compact preset values are strictly verified', () {
      const compact = ResponsiveSpacing.compact;
      expect(compact.tier, equals(ResponsiveSpacingTier.compact));
      expect(compact.xxs, equals(2.0));
      expect(compact.xs, equals(4.0));
      expect(compact.sm, equals(8.0));
      expect(compact.md, equals(12.0));
      expect(compact.lg, equals(16.0));
      expect(compact.xl, equals(20.0));
      expect(compact.xxl, equals(28.0));
      expect(compact.gutter, equals(12.0));
      expect(compact.pagePadding, equals(const EdgeInsets.all(16.0)));
      expect(compact.cardPadding, equals(const EdgeInsets.all(12.0)));
    });

    test('ResponsiveSpacing.regular preset values are strictly verified', () {
      const regular = ResponsiveSpacing.regular;
      expect(regular.tier, equals(ResponsiveSpacingTier.regular));
      expect(regular.xxs, equals(3.0));
      expect(regular.xs, equals(6.0));
      expect(regular.sm, equals(12.0));
      expect(regular.md, equals(16.0));
      expect(regular.lg, equals(24.0));
      expect(regular.xl, equals(32.0));
      expect(regular.xxl, equals(40.0));
      expect(regular.gutter, equals(16.0));
      expect(regular.pagePadding, equals(const EdgeInsets.all(24.0)));
      expect(regular.cardPadding, equals(const EdgeInsets.all(16.0)));
    });

    test('ResponsiveSpacing.expanded preset values are strictly verified', () {
      const expanded = ResponsiveSpacing.expanded;
      expect(expanded.tier, equals(ResponsiveSpacingTier.expanded));
      expect(expanded.xxs, equals(4.0));
      expect(expanded.xs, equals(8.0));
      expect(expanded.sm, equals(16.0));
      expect(expanded.md, equals(24.0));
      expect(expanded.lg, equals(32.0));
      expect(expanded.xl, equals(40.0));
      expect(expanded.xxl, equals(48.0));
      expect(expanded.gutter, equals(24.0));
      expect(expanded.pagePadding, equals(const EdgeInsets.all(32.0)));
      expect(expanded.cardPadding, equals(const EdgeInsets.all(24.0)));
    });
  });

  group('ResponsiveSpacing.fromWidth Viewport Tier Mapping & Boundaries', () {
    test('maps compact viewports (< 768px): 320px, 390px, 767.9px', () {
      final s320 = ResponsiveSpacing.fromWidth(320.0);
      expect(s320, equals(ResponsiveSpacing.compact));
      expect(s320.tier, equals(ResponsiveSpacingTier.compact));

      final s390 = ResponsiveSpacing.fromWidth(390.0);
      expect(s390, equals(ResponsiveSpacing.compact));
      expect(s390.tier, equals(ResponsiveSpacingTier.compact));

      final s767 = ResponsiveSpacing.fromWidth(767.9);
      expect(s767, equals(ResponsiveSpacing.compact));
      expect(s767.tier, equals(ResponsiveSpacingTier.compact));
    });

    test('maps regular viewports (768px – 1200px): 768.0px, 834px, 1024px, 1200.0px', () {
      final s768 = ResponsiveSpacing.fromWidth(AppBreakpoints.mobileMax);
      expect(s768, equals(ResponsiveSpacing.regular));
      expect(s768.tier, equals(ResponsiveSpacingTier.regular));

      final s834 = ResponsiveSpacing.fromWidth(834.0);
      expect(s834, equals(ResponsiveSpacing.regular));
      expect(s834.tier, equals(ResponsiveSpacingTier.regular));

      final s1024 = ResponsiveSpacing.fromWidth(1024.0);
      expect(s1024, equals(ResponsiveSpacing.regular));
      expect(s1024.tier, equals(ResponsiveSpacingTier.regular));

      final s1200 = ResponsiveSpacing.fromWidth(AppBreakpoints.tabletMax);
      expect(s1200, equals(ResponsiveSpacing.regular));
      expect(s1200.tier, equals(ResponsiveSpacingTier.regular));
    });

    test('maps expanded viewports (> 1200px): 1200.1px, 1440px, 1920px', () {
      final s12001 = ResponsiveSpacing.fromWidth(1200.1);
      expect(s12001, equals(ResponsiveSpacing.expanded));
      expect(s12001.tier, equals(ResponsiveSpacingTier.expanded));

      final s1440 = ResponsiveSpacing.fromWidth(1440.0);
      expect(s1440, equals(ResponsiveSpacing.expanded));
      expect(s1440.tier, equals(ResponsiveSpacingTier.expanded));

      final s1920 = ResponsiveSpacing.fromWidth(1920.0);
      expect(s1920, equals(ResponsiveSpacing.expanded));
      expect(s1920.tier, equals(ResponsiveSpacingTier.expanded));
    });
  });

  group('ResponsiveSpacing Inset & Symmetric Getters', () {
    test('all-sides padding insets match corresponding numeric tokens across tiers', () {
      for (final spacing in [
        ResponsiveSpacing.compact,
        ResponsiveSpacing.regular,
        ResponsiveSpacing.expanded,
      ]) {
        expect(spacing.paddingXxs, equals(EdgeInsets.all(spacing.xxs)));
        expect(spacing.paddingXs, equals(EdgeInsets.all(spacing.xs)));
        expect(spacing.paddingSm, equals(EdgeInsets.all(spacing.sm)));
        expect(spacing.paddingMd, equals(EdgeInsets.all(spacing.md)));
        expect(spacing.paddingLg, equals(EdgeInsets.all(spacing.lg)));
        expect(spacing.paddingXl, equals(EdgeInsets.all(spacing.xl)));
        expect(spacing.paddingXxl, equals(EdgeInsets.all(spacing.xxl)));
      }
    });

    test('symmetric horizontal insets match corresponding numeric tokens across tiers', () {
      for (final spacing in [
        ResponsiveSpacing.compact,
        ResponsiveSpacing.regular,
        ResponsiveSpacing.expanded,
      ]) {
        expect(
          spacing.horizontalXs,
          equals(EdgeInsets.symmetric(horizontal: spacing.xs)),
        );
        expect(
          spacing.horizontalSm,
          equals(EdgeInsets.symmetric(horizontal: spacing.sm)),
        );
        expect(
          spacing.horizontalMd,
          equals(EdgeInsets.symmetric(horizontal: spacing.md)),
        );
        expect(
          spacing.horizontalLg,
          equals(EdgeInsets.symmetric(horizontal: spacing.lg)),
        );
        expect(
          spacing.horizontalXl,
          equals(EdgeInsets.symmetric(horizontal: spacing.xl)),
        );
      }
    });

    test('symmetric vertical insets match corresponding numeric tokens across tiers', () {
      for (final spacing in [
        ResponsiveSpacing.compact,
        ResponsiveSpacing.regular,
        ResponsiveSpacing.expanded,
      ]) {
        expect(
          spacing.verticalXs,
          equals(EdgeInsets.symmetric(vertical: spacing.xs)),
        );
        expect(
          spacing.verticalSm,
          equals(EdgeInsets.symmetric(vertical: spacing.sm)),
        );
        expect(
          spacing.verticalMd,
          equals(EdgeInsets.symmetric(vertical: spacing.md)),
        );
        expect(
          spacing.verticalLg,
          equals(EdgeInsets.symmetric(vertical: spacing.lg)),
        );
        expect(
          spacing.verticalXl,
          equals(EdgeInsets.symmetric(vertical: spacing.xl)),
        );
      }
    });
  });

  group('ResponsiveSpacing Equality, HashCode, and ToString', () {
    test('value equality holds for identical instances and presets', () {
      final xxsValue = double.parse('2.0');
      final customInstance = ResponsiveSpacing(
        tier: ResponsiveSpacingTier.compact,
        xxs: xxsValue,
        xs: 4.0,
        sm: 8.0,
        md: 12.0,
        lg: 16.0,
        xl: 20.0,
        xxl: 28.0,
        gutter: 12.0,
        pagePadding: const EdgeInsets.all(16.0),
        cardPadding: const EdgeInsets.all(12.0),
      );

      expect(ResponsiveSpacing.compact, equals(customInstance));
      expect(ResponsiveSpacing.compact, isNot(equals(ResponsiveSpacing.regular)));
      expect(ResponsiveSpacing.regular, isNot(equals(ResponsiveSpacing.expanded)));

      final differentTier = ResponsiveSpacing(
        tier: ResponsiveSpacingTier.regular,
        xxs: xxsValue,
        xs: 4.0,
        sm: 8.0,
        md: 12.0,
        lg: 16.0,
        xl: 20.0,
        xxl: 28.0,
        gutter: 12.0,
        pagePadding: const EdgeInsets.all(16.0),
        cardPadding: const EdgeInsets.all(12.0),
      );
      expect(customInstance, isNot(equals(differentTier)));
    });

    test('hashCode matches for equal instances and differs for different instances', () {
      final xxsValue = double.parse('2.0');
      final customCompact = ResponsiveSpacing(
        tier: ResponsiveSpacingTier.compact,
        xxs: xxsValue,
        xs: 4.0,
        sm: 8.0,
        md: 12.0,
        lg: 16.0,
        xl: 20.0,
        xxl: 28.0,
        gutter: 12.0,
        pagePadding: const EdgeInsets.all(16.0),
        cardPadding: const EdgeInsets.all(12.0),
      );

      expect(customCompact.hashCode, equals(ResponsiveSpacing.compact.hashCode));
      expect(ResponsiveSpacing.compact.hashCode, isNot(equals(ResponsiveSpacing.regular.hashCode)));
    });

    test('toString includes tier name and key properties', () {
      final description = ResponsiveSpacing.compact.toString();
      expect(description, contains('ResponsiveSpacing'));
      expect(description, contains('tier: compact'));
      expect(description, contains('gutter: 12.0'));
      expect(description, contains('pagePadding: EdgeInsets.all(16.0)'));
    });
  });

  group('ResponsiveSpacing.of and context.responsiveSpacing Widget Tests', () {
    testWidgets('resolves compact tier on narrow mobile (375x812)', (tester) async {
      late ResponsiveSpacing resolvedDirect;
      late ResponsiveSpacing resolvedExtension;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(375.0, 812.0)),
          child: Builder(
            builder: (context) {
              resolvedDirect = ResponsiveSpacing.of(context);
              resolvedExtension = context.responsiveSpacing;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolvedDirect, equals(ResponsiveSpacing.compact));
      expect(resolvedExtension, equals(ResponsiveSpacing.compact));
      expect(resolvedExtension.tier, equals(ResponsiveSpacingTier.compact));
      expect(resolvedExtension.gutter, equals(12.0));
      expect(resolvedExtension.pagePadding, equals(const EdgeInsets.all(16.0)));
    });

    testWidgets('resolves regular tier on tablet (834x1194)', (tester) async {
      late ResponsiveSpacing resolvedDirect;
      late ResponsiveSpacing resolvedExtension;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(834.0, 1194.0)),
          child: Builder(
            builder: (context) {
              resolvedDirect = ResponsiveSpacing.of(context);
              resolvedExtension = context.responsiveSpacing;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolvedDirect, equals(ResponsiveSpacing.regular));
      expect(resolvedExtension, equals(ResponsiveSpacing.regular));
      expect(resolvedExtension.tier, equals(ResponsiveSpacingTier.regular));
      expect(resolvedExtension.gutter, equals(16.0));
      expect(resolvedExtension.pagePadding, equals(const EdgeInsets.all(24.0)));
    });

    testWidgets('resolves expanded tier on desktop (1440x900)', (tester) async {
      late ResponsiveSpacing resolvedDirect;
      late ResponsiveSpacing resolvedExtension;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(1440.0, 900.0)),
          child: Builder(
            builder: (context) {
              resolvedDirect = ResponsiveSpacing.of(context);
              resolvedExtension = context.responsiveSpacing;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolvedDirect, equals(ResponsiveSpacing.expanded));
      expect(resolvedExtension, equals(ResponsiveSpacing.expanded));
      expect(resolvedExtension.tier, equals(ResponsiveSpacingTier.expanded));
      expect(resolvedExtension.gutter, equals(24.0));
      expect(resolvedExtension.pagePadding, equals(const EdgeInsets.all(32.0)));
    });

    testWidgets('dynamically reacts to MediaQuery size updates', (tester) async {
      double currentWidth = 360.0;
      late ResponsiveSpacing activeSpacing;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              return MediaQuery(
                data: MediaQueryData(size: Size(currentWidth, 800.0)),
                child: Builder(
                  builder: (innerContext) {
                    activeSpacing = innerContext.responsiveSpacing;
                    return Scaffold(
                      body: Column(
                        children: [
                          Text('Tier: ${activeSpacing.tier.name}'),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                currentWidth = 800.0;
                              });
                            },
                            child: const Text('To Tablet'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                currentWidth = 1440.0;
                              });
                            },
                            child: const Text('To Desktop'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      );

      expect(activeSpacing, equals(ResponsiveSpacing.compact));
      expect(find.text('Tier: compact'), findsOneWidget);

      await tester.tap(find.text('To Tablet'));
      await tester.pumpAndSettle();
      expect(activeSpacing, equals(ResponsiveSpacing.regular));
      expect(find.text('Tier: regular'), findsOneWidget);

      await tester.tap(find.text('To Desktop'));
      await tester.pumpAndSettle();
      expect(activeSpacing, equals(ResponsiveSpacing.expanded));
      expect(find.text('Tier: expanded'), findsOneWidget);
    });
  });
}
