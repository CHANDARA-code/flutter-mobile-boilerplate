import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/responsive/responsive_layout.dart';
import 'package:repository_pattern/core/design_system/tokens/app_responsive_spacing.dart';

void main() {
  group('ResponsiveSpacing.of — breakpoint token sets', () {
    // Helper: injects a MediaQuery with an explicit size, bypassing MaterialApp's
    // binding-derived MediaQuery, so ResponsiveSpacing.of reads the exact width.
    Widget buildAtWidth(double width) {
      return MediaQuery(
        data: MediaQueryData(size: Size(width, 800)),
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: _SpacingTestWidget(),
        ),
      );
    }

    testWidgets('width=320 → compact tier (gutter=8, contentPadding=12)',
        (tester) async {
      await tester.pumpWidget(buildAtWidth(320));
      await tester.pumpAndSettle();

      final state = tester.state<_SpacingTestWidgetState>(
        find.byType(_SpacingTestWidget),
      );
      expect(state.lastSpacing?.tier, SpacingTier.compact);
      expect(state.lastSpacing?.gutter, 8.0);
      expect(state.lastSpacing?.contentPadding, 12.0);
      expect(state.lastSpacing?.cardGap, 8.0);
    });

    testWidgets('width=900 → regular tier (gutter=16, contentPadding=24)',
        (tester) async {
      await tester.pumpWidget(buildAtWidth(900));
      await tester.pumpAndSettle();

      final state = tester.state<_SpacingTestWidgetState>(
        find.byType(_SpacingTestWidget),
      );
      expect(state.lastSpacing?.tier, SpacingTier.regular);
      expect(state.lastSpacing?.gutter, 16.0);
      expect(state.lastSpacing?.contentPadding, 24.0);
      expect(state.lastSpacing?.cardGap, 12.0);
    });

    testWidgets('width=1280 → expanded tier (gutter=24, contentPadding=32)',
        (tester) async {
      await tester.pumpWidget(buildAtWidth(1280));
      await tester.pumpAndSettle();

      final state = tester.state<_SpacingTestWidgetState>(
        find.byType(_SpacingTestWidget),
      );
      expect(state.lastSpacing?.tier, SpacingTier.expanded);
      expect(state.lastSpacing?.gutter, 24.0);
      expect(state.lastSpacing?.contentPadding, 32.0);
      expect(state.lastSpacing?.cardGap, 16.0);
    });
  });

  // ── Static factory tests (no BuildContext needed) ─────────────────────────
  group('ResponsiveSpacing static factories', () {
    test('compact() returns compact tier', () {
      final d = ResponsiveSpacing.compact();
      expect(d.tier, SpacingTier.compact);
      expect(d.gutter, 8.0);
      expect(d.contentPadding, 12.0);
    });

    test('regular() returns regular tier', () {
      final d = ResponsiveSpacing.regular();
      expect(d.tier, SpacingTier.regular);
      expect(d.gutter, 16.0);
      expect(d.contentPadding, 24.0);
    });

    test('expanded() returns expanded tier', () {
      final d = ResponsiveSpacing.expanded();
      expect(d.tier, SpacingTier.expanded);
      expect(d.gutter, 24.0);
      expect(d.contentPadding, 32.0);
    });

    test('horizontalInsets uses contentPadding as symmetric horizontal', () {
      final d = ResponsiveSpacing.regular();
      expect(d.horizontalInsets, const EdgeInsets.symmetric(horizontal: 24.0));
    });

    test('allInsets uses contentPadding as all-sides', () {
      final d = ResponsiveSpacing.compact();
      expect(d.allInsets, const EdgeInsets.all(12.0));
    });
  });

  // ── Breakpoint boundary tests ─────────────────────────────────────────────
  group('AppBreakpoints constants', () {
    test('mobileMax is 768.0', () {
      expect(AppBreakpoints.mobileMax, 768.0);
    });
    test('tabletMax is 1200.0', () {
      expect(AppBreakpoints.tabletMax, 1200.0);
    });
  });
}

// ── Helper widget ─────────────────────────────────────────────────────────────
class _SpacingTestWidget extends StatefulWidget {
  const _SpacingTestWidget();

  @override
  State<_SpacingTestWidget> createState() => _SpacingTestWidgetState();
}

class _SpacingTestWidgetState extends State<_SpacingTestWidget> {
  ResponsiveSpacingData? lastSpacing;

  @override
  Widget build(BuildContext context) {
    lastSpacing = ResponsiveSpacing.of(context);
    return const SizedBox.expand();
  }
}
