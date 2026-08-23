import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/responsive/responsive_layout.dart';
import 'package:repository_pattern/core/extensions/context_extensions.dart';

void main() {
  group('Adversarial Boundary & Extreme Viewport Width Stress Tests', () {
    test('Boundary values around mobile/compact threshold (768.0)', () {
      final testCases = <double, ResponsiveSpacingTier>{
        -1000000.0: ResponsiveSpacingTier.compact,
        -100.0: ResponsiveSpacingTier.compact,
        -1.0: ResponsiveSpacingTier.compact,
        -0.0000001: ResponsiveSpacingTier.compact,
        0.0: ResponsiveSpacingTier.compact,
        0.0000001: ResponsiveSpacingTier.compact,
        1.0: ResponsiveSpacingTier.compact,
        100.0: ResponsiveSpacingTier.compact,
        319.9: ResponsiveSpacingTier.compact,
        320.0: ResponsiveSpacingTier.compact,
        320.1: ResponsiveSpacingTier.compact,
        375.0: ResponsiveSpacingTier.compact,
        390.0: ResponsiveSpacingTier.compact,
        414.0: ResponsiveSpacingTier.compact,
        600.0: ResponsiveSpacingTier.compact,
        767.0: ResponsiveSpacingTier.compact,
        767.9: ResponsiveSpacingTier.compact,
        767.99: ResponsiveSpacingTier.compact,
        767.999999: ResponsiveSpacingTier.compact,
        768.0: ResponsiveSpacingTier.regular,
        768.000001: ResponsiveSpacingTier.regular,
        768.1: ResponsiveSpacingTier.regular,
        769.0: ResponsiveSpacingTier.regular,
      };

      for (final entry in testCases.entries) {
        final spacing = ResponsiveSpacing.fromWidth(entry.key);
        expect(
          spacing.tier,
          equals(entry.value),
          reason: 'Width ${entry.key} failed to resolve to ${entry.value}',
        );
        if (entry.value == ResponsiveSpacingTier.compact) {
          expect(spacing, equals(ResponsiveSpacing.compact));
        } else {
          expect(spacing, equals(ResponsiveSpacing.regular));
        }
      }

      // Explicit check with AppBreakpoints constant
      final breakpointSpacing = ResponsiveSpacing.fromWidth(AppBreakpoints.mobileMax);
      expect(breakpointSpacing.tier, equals(ResponsiveSpacingTier.regular));
      expect(breakpointSpacing, equals(ResponsiveSpacing.regular));
    });

    test('Boundary values around tablet/desktop threshold (1200.0)', () {
      final testCases = <double, ResponsiveSpacingTier>{
        834.0: ResponsiveSpacingTier.regular,
        1024.0: ResponsiveSpacingTier.regular,
        1100.0: ResponsiveSpacingTier.regular,
        1199.0: ResponsiveSpacingTier.regular,
        1199.9: ResponsiveSpacingTier.regular,
        1199.99: ResponsiveSpacingTier.regular,
        1199.999999: ResponsiveSpacingTier.regular,
        1200.0: ResponsiveSpacingTier.regular,
        1200.000001: ResponsiveSpacingTier.expanded,
        1200.1: ResponsiveSpacingTier.expanded,
        1201.0: ResponsiveSpacingTier.expanded,
        1440.0: ResponsiveSpacingTier.expanded,
        1920.0: ResponsiveSpacingTier.expanded,
        2560.0: ResponsiveSpacingTier.expanded,
        3840.0: ResponsiveSpacingTier.expanded,
        5000.0: ResponsiveSpacingTier.expanded,
        1000000.0: ResponsiveSpacingTier.expanded,
      };

      for (final entry in testCases.entries) {
        final spacing = ResponsiveSpacing.fromWidth(entry.key);
        expect(
          spacing.tier,
          equals(entry.value),
          reason: 'Width ${entry.key} failed to resolve to ${entry.value}',
        );
        if (entry.value == ResponsiveSpacingTier.regular) {
          expect(spacing, equals(ResponsiveSpacing.regular));
        } else {
          expect(spacing, equals(ResponsiveSpacing.expanded));
        }
      }

      // Explicit check with AppBreakpoints constant
      final breakpointSpacing = ResponsiveSpacing.fromWidth(AppBreakpoints.tabletMax);
      expect(breakpointSpacing.tier, equals(ResponsiveSpacingTier.regular));
      expect(breakpointSpacing, equals(ResponsiveSpacing.regular));
    });

    test('Special IEEE 754 floating point values (infinity, -infinity, NaN)', () {
      // Positive infinity should map to expanded
      final posInf = ResponsiveSpacing.fromWidth(double.infinity);
      expect(posInf.tier, equals(ResponsiveSpacingTier.expanded));
      expect(posInf, equals(ResponsiveSpacing.expanded));

      // Negative infinity should safely map to compact
      final negInf = ResponsiveSpacing.fromWidth(double.negativeInfinity);
      expect(negInf.tier, equals(ResponsiveSpacingTier.compact));
      expect(negInf, equals(ResponsiveSpacing.compact));

      // NaN comparisons return false in Dart, so NaN falls through to compact safely without throwing
      final nanSpacing = ResponsiveSpacing.fromWidth(double.nan);
      expect(nanSpacing.tier, equals(ResponsiveSpacingTier.compact));
      expect(nanSpacing, equals(ResponsiveSpacing.compact));
    });

    test('Randomized fuzz testing across 3000 randomized viewport widths', () {
      final random = math.Random(42);

      // Compact range: -1000.0 to 767.999
      for (var i = 0; i < 1000; i++) {
        final width = -1000.0 + random.nextDouble() * (767.999 - (-1000.0));
        final resolved = ResponsiveSpacing.fromWidth(width);
        expect(resolved.tier, equals(ResponsiveSpacingTier.compact));
        expect(resolved, equals(ResponsiveSpacing.compact));
      }

      // Regular range: 768.0 to 1200.0
      for (var i = 0; i < 1000; i++) {
        final width = 768.0 + random.nextDouble() * (1200.0 - 768.0);
        final resolved = ResponsiveSpacing.fromWidth(width);
        expect(resolved.tier, equals(ResponsiveSpacingTier.regular));
        expect(resolved, equals(ResponsiveSpacing.regular));
      }

      // Expanded range: 1200.001 to 100000.0
      for (var i = 0; i < 1000; i++) {
        final width = 1200.001 + random.nextDouble() * (100000.0 - 1200.001);
        final resolved = ResponsiveSpacing.fromWidth(width);
        expect(resolved.tier, equals(ResponsiveSpacingTier.expanded));
        expect(resolved, equals(ResponsiveSpacing.expanded));
      }
    });
  });

  group('Token Monotonicity Verification', () {
    const compact = ResponsiveSpacing.compact;
    const regular = ResponsiveSpacing.regular;
    const expanded = ResponsiveSpacing.expanded;

    test('Inter-tier monotonicity: all tokens strictly increase from compact -> regular -> expanded', () {
      // xxs
      expect(compact.xxs, lessThan(regular.xxs));
      expect(regular.xxs, lessThan(expanded.xxs));

      // xs
      expect(compact.xs, lessThan(regular.xs));
      expect(regular.xs, lessThan(expanded.xs));

      // sm
      expect(compact.sm, lessThan(regular.sm));
      expect(regular.sm, lessThan(expanded.sm));

      // md
      expect(compact.md, lessThan(regular.md));
      expect(regular.md, lessThan(expanded.md));

      // lg
      expect(compact.lg, lessThan(regular.lg));
      expect(regular.lg, lessThan(expanded.lg));

      // xl
      expect(compact.xl, lessThan(regular.xl));
      expect(regular.xl, lessThan(expanded.xl));

      // xxl
      expect(compact.xxl, lessThan(regular.xxl));
      expect(regular.xxl, lessThan(expanded.xxl));

      // gutter
      expect(compact.gutter, lessThan(regular.gutter));
      expect(regular.gutter, lessThan(expanded.gutter));

      // pagePadding (all 4 dimensions)
      expect(compact.pagePadding.left, lessThan(regular.pagePadding.left));
      expect(regular.pagePadding.left, lessThan(expanded.pagePadding.left));
      expect(compact.pagePadding.top, lessThan(regular.pagePadding.top));
      expect(regular.pagePadding.top, lessThan(expanded.pagePadding.top));
      expect(compact.pagePadding.right, lessThan(regular.pagePadding.right));
      expect(regular.pagePadding.right, lessThan(expanded.pagePadding.right));
      expect(compact.pagePadding.bottom, lessThan(regular.pagePadding.bottom));
      expect(regular.pagePadding.bottom, lessThan(expanded.pagePadding.bottom));

      // cardPadding (all 4 dimensions)
      expect(compact.cardPadding.left, lessThan(regular.cardPadding.left));
      expect(regular.cardPadding.left, lessThan(expanded.cardPadding.left));
      expect(compact.cardPadding.top, lessThan(regular.cardPadding.top));
      expect(regular.cardPadding.top, lessThan(expanded.cardPadding.top));
      expect(compact.cardPadding.right, lessThan(regular.cardPadding.right));
      expect(regular.cardPadding.right, lessThan(expanded.cardPadding.right));
      expect(compact.cardPadding.bottom, lessThan(regular.cardPadding.bottom));
      expect(regular.cardPadding.bottom, lessThan(expanded.cardPadding.bottom));
    });

    test('Intra-tier monotonicity: scalar tokens strictly increase within each tier', () {
      for (final spacing in [compact, regular, expanded]) {
        expect(spacing.xxs, lessThan(spacing.xs));
        expect(spacing.xs, lessThan(spacing.sm));
        expect(spacing.sm, lessThan(spacing.md));
        expect(spacing.md, lessThan(spacing.lg));
        expect(spacing.lg, lessThan(spacing.xl));
        expect(spacing.xl, lessThan(spacing.xxl));
      }
    });

    test('Structural proportion invariants: cardPadding <= pagePadding across all tiers', () {
      for (final spacing in [compact, regular, expanded]) {
        expect(spacing.cardPadding.left, lessThanOrEqualTo(spacing.pagePadding.left));
        expect(spacing.cardPadding.top, lessThanOrEqualTo(spacing.pagePadding.top));
        expect(spacing.cardPadding.right, lessThanOrEqualTo(spacing.pagePadding.right));
        expect(spacing.cardPadding.bottom, lessThanOrEqualTo(spacing.pagePadding.bottom));
      }
    });
  });

  group('Mathematical Invariant Tests for Derived Getters', () {
    for (final spacing in [
      ResponsiveSpacing.compact,
      ResponsiveSpacing.regular,
      ResponsiveSpacing.expanded,
    ]) {
      test('all-sides padding getters match exact token values for tier ${spacing.tier.name}', () {
        expect(spacing.paddingXxs, equals(EdgeInsets.all(spacing.xxs)));
        expect(spacing.paddingXs, equals(EdgeInsets.all(spacing.xs)));
        expect(spacing.paddingSm, equals(EdgeInsets.all(spacing.sm)));
        expect(spacing.paddingMd, equals(EdgeInsets.all(spacing.md)));
        expect(spacing.paddingLg, equals(EdgeInsets.all(spacing.lg)));
        expect(spacing.paddingXl, equals(EdgeInsets.all(spacing.xl)));
        expect(spacing.paddingXxl, equals(EdgeInsets.all(spacing.xxl)));
      });

      test('symmetric horizontal insets match exact token values for tier ${spacing.tier.name}', () {
        expect(spacing.horizontalXs, equals(EdgeInsets.symmetric(horizontal: spacing.xs)));
        expect(spacing.horizontalSm, equals(EdgeInsets.symmetric(horizontal: spacing.sm)));
        expect(spacing.horizontalMd, equals(EdgeInsets.symmetric(horizontal: spacing.md)));
        expect(spacing.horizontalLg, equals(EdgeInsets.symmetric(horizontal: spacing.lg)));
        expect(spacing.horizontalXl, equals(EdgeInsets.symmetric(horizontal: spacing.xl)));
      });

      test('symmetric vertical insets match exact token values for tier ${spacing.tier.name}', () {
        expect(spacing.verticalXs, equals(EdgeInsets.symmetric(vertical: spacing.xs)));
        expect(spacing.verticalSm, equals(EdgeInsets.symmetric(vertical: spacing.sm)));
        expect(spacing.verticalMd, equals(EdgeInsets.symmetric(vertical: spacing.md)));
        expect(spacing.verticalLg, equals(EdgeInsets.symmetric(vertical: spacing.lg)));
        expect(spacing.verticalXl, equals(EdgeInsets.symmetric(vertical: spacing.xl)));
      });
    }
  });

  group('Value Equality, Hash Code, and Immutability Stress Tests', () {
    test('Equality satisfies equivalence relation (Reflexive, Symmetric, Transitive)', () {
      final a = ResponsiveSpacing.fromWidth(400.0);
      // ignore: use_named_constants
      const b = ResponsiveSpacing(
        tier: ResponsiveSpacingTier.compact,
        xxs: 2.0,
        xs: 4.0,
        sm: 8.0,
        md: 12.0,
        lg: 16.0,
        xl: 20.0,
        xxl: 28.0,
        gutter: 12.0,
        pagePadding: EdgeInsets.all(16.0),
        cardPadding: EdgeInsets.all(12.0),
      );
      const c = ResponsiveSpacing.compact;

      // Reflexivity
      expect(a == a, isTrue);
      expect(b == b, isTrue);
      expect(c == c, isTrue);

      // Symmetry
      expect(a == b, isTrue);
      expect(b == a, isTrue);
      expect(b == c, isTrue);
      expect(c == b, isTrue);

      // Transitivity
      expect(a == c, isTrue);
      expect(c == a, isTrue);

      // HashCode consistency
      expect(a.hashCode, equals(b.hashCode));
      expect(b.hashCode, equals(c.hashCode));
    });

    test('Field-by-field inequality discrimination', () {
      const base = ResponsiveSpacing.compact;

      // Tier mutation
      expect(
        base ==
            const ResponsiveSpacing(
              tier: ResponsiveSpacingTier.regular,
              xxs: 2.0,
              xs: 4.0,
              sm: 8.0,
              md: 12.0,
              lg: 16.0,
              xl: 20.0,
              xxl: 28.0,
              gutter: 12.0,
              pagePadding: EdgeInsets.all(16.0),
              cardPadding: EdgeInsets.all(12.0),
            ),
        isFalse,
      );

      // xxs mutation
      expect(
        base ==
            const ResponsiveSpacing(
              tier: ResponsiveSpacingTier.compact,
              xxs: 2.1,
              xs: 4.0,
              sm: 8.0,
              md: 12.0,
              lg: 16.0,
              xl: 20.0,
              xxl: 28.0,
              gutter: 12.0,
              pagePadding: EdgeInsets.all(16.0),
              cardPadding: EdgeInsets.all(12.0),
            ),
        isFalse,
      );

      // xs mutation
      expect(
        base ==
            const ResponsiveSpacing(
              tier: ResponsiveSpacingTier.compact,
              xxs: 2.0,
              xs: 4.5,
              sm: 8.0,
              md: 12.0,
              lg: 16.0,
              xl: 20.0,
              xxl: 28.0,
              gutter: 12.0,
              pagePadding: EdgeInsets.all(16.0),
              cardPadding: EdgeInsets.all(12.0),
            ),
        isFalse,
      );

      // sm mutation
      expect(
        base ==
            const ResponsiveSpacing(
              tier: ResponsiveSpacingTier.compact,
              xxs: 2.0,
              xs: 4.0,
              sm: 8.5,
              md: 12.0,
              lg: 16.0,
              xl: 20.0,
              xxl: 28.0,
              gutter: 12.0,
              pagePadding: EdgeInsets.all(16.0),
              cardPadding: EdgeInsets.all(12.0),
            ),
        isFalse,
      );

      // md mutation
      expect(
        base ==
            const ResponsiveSpacing(
              tier: ResponsiveSpacingTier.compact,
              xxs: 2.0,
              xs: 4.0,
              sm: 8.0,
              md: 12.5,
              lg: 16.0,
              xl: 20.0,
              xxl: 28.0,
              gutter: 12.0,
              pagePadding: EdgeInsets.all(16.0),
              cardPadding: EdgeInsets.all(12.0),
            ),
        isFalse,
      );

      // lg mutation
      expect(
        base ==
            const ResponsiveSpacing(
              tier: ResponsiveSpacingTier.compact,
              xxs: 2.0,
              xs: 4.0,
              sm: 8.0,
              md: 12.0,
              lg: 16.5,
              xl: 20.0,
              xxl: 28.0,
              gutter: 12.0,
              pagePadding: EdgeInsets.all(16.0),
              cardPadding: EdgeInsets.all(12.0),
            ),
        isFalse,
      );

      // xl mutation
      expect(
        base ==
            const ResponsiveSpacing(
              tier: ResponsiveSpacingTier.compact,
              xxs: 2.0,
              xs: 4.0,
              sm: 8.0,
              md: 12.0,
              lg: 16.0,
              xl: 20.5,
              xxl: 28.0,
              gutter: 12.0,
              pagePadding: EdgeInsets.all(16.0),
              cardPadding: EdgeInsets.all(12.0),
            ),
        isFalse,
      );

      // xxl mutation
      expect(
        base ==
            const ResponsiveSpacing(
              tier: ResponsiveSpacingTier.compact,
              xxs: 2.0,
              xs: 4.0,
              sm: 8.0,
              md: 12.0,
              lg: 16.0,
              xl: 20.0,
              xxl: 28.5,
              gutter: 12.0,
              pagePadding: EdgeInsets.all(16.0),
              cardPadding: EdgeInsets.all(12.0),
            ),
        isFalse,
      );

      // gutter mutation
      expect(
        base ==
            const ResponsiveSpacing(
              tier: ResponsiveSpacingTier.compact,
              xxs: 2.0,
              xs: 4.0,
              sm: 8.0,
              md: 12.0,
              lg: 16.0,
              xl: 20.0,
              xxl: 28.0,
              gutter: 12.5,
              pagePadding: EdgeInsets.all(16.0),
              cardPadding: EdgeInsets.all(12.0),
            ),
        isFalse,
      );

      // pagePadding mutation
      expect(
        base ==
            const ResponsiveSpacing(
              tier: ResponsiveSpacingTier.compact,
              xxs: 2.0,
              xs: 4.0,
              sm: 8.0,
              md: 12.0,
              lg: 16.0,
              xl: 20.0,
              xxl: 28.0,
              gutter: 12.0,
              pagePadding: EdgeInsets.all(16.5),
              cardPadding: EdgeInsets.all(12.0),
            ),
        isFalse,
      );

      // cardPadding mutation
      expect(
        base ==
            const ResponsiveSpacing(
              tier: ResponsiveSpacingTier.compact,
              xxs: 2.0,
              xs: 4.0,
              sm: 8.0,
              md: 12.0,
              lg: 16.0,
              xl: 20.0,
              xxl: 28.0,
              gutter: 12.0,
              pagePadding: EdgeInsets.all(16.0),
              cardPadding: EdgeInsets.all(12.5),
            ),
        isFalse,
      );
    });

    test('HashCode distinctness across tiers and different objects', () {
      final hashes = <int>{
        ResponsiveSpacing.compact.hashCode,
        ResponsiveSpacing.regular.hashCode,
        ResponsiveSpacing.expanded.hashCode,
      };
      expect(hashes.length, equals(3), reason: 'Hash codes across all three presets must be distinct');
    });

    test('Type inequality checks', () {
      const Object base = ResponsiveSpacing.compact;
      const Object stringObj = 'String';
      const Object intObj = 42;
      expect(base == stringObj, isFalse);
      expect(base == intObj, isFalse);
    });
  });

  group('BuildContext Extension Integration Stress Tests', () {
    testWidgets('Stress test context.responsiveSpacing with extreme viewport configurations', (tester) async {
      final widths = [
        0.0,
        1.0,
        319.9,
        320.0,
        375.0,
        767.9,
        768.0,
        1024.0,
        1200.0,
        1200.1,
        2560.0,
        5000.0,
      ];

      for (final w in widths) {
        late ResponsiveSpacing resolvedExtension;
        late ResponsiveSpacing resolvedDirect;

        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(size: Size(w, 800.0)),
            child: Builder(
              builder: (context) {
                resolvedExtension = context.responsiveSpacing;
                resolvedDirect = ResponsiveSpacing.of(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        final expected = ResponsiveSpacing.fromWidth(w);
        expect(resolvedExtension, equals(expected));
        expect(resolvedDirect, equals(expected));
        expect(resolvedExtension.tier, equals(expected.tier));
      }
    });
  });
}
