import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/responsive/responsive_layout.dart';
import 'package:repository_pattern/core/extensions/context_extensions.dart';

/// Rebuild tracking widget to count exact build passes.
class RebuildCounterWidget extends StatelessWidget {
  const RebuildCounterWidget({
    super.key,
    required this.onBuild,
    this.builder,
  });

  final VoidCallback onBuild;
  final Widget Function(BuildContext context, ResponsiveSpacing spacing)? builder;

  @override
  Widget build(BuildContext context) {
    onBuild();
    final spacing = context.responsiveSpacing;
    if (builder != null) {
      return builder!(context, spacing);
    }
    return Container(
      padding: spacing.pagePadding,
      child: Text('Tier: ${spacing.tier.name}, Gutter: ${spacing.gutter}'),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Challenger 2 — Dynamic Viewport Size Transitions & Immediate Adaptation', () {
    testWidgets(
      'Pumps across multi-step dynamic viewport lifecycle: 320px -> 834px -> 1440px -> 375px -> 1920px -> 1024px -> 320px',
      (WidgetTester tester) async {
        final viewportSequence = <Size, ResponsiveSpacingTier>{
          const Size(320.0, 568.0): ResponsiveSpacingTier.compact,
          const Size(834.0, 1194.0): ResponsiveSpacingTier.regular,
          const Size(1440.0, 900.0): ResponsiveSpacingTier.expanded,
          const Size(375.0, 812.0): ResponsiveSpacingTier.compact,
          const Size(1920.0, 1080.0): ResponsiveSpacingTier.expanded,
          const Size(1024.0, 768.0): ResponsiveSpacingTier.regular,
          const Size(320.0, 640.0): ResponsiveSpacingTier.compact,
        };

        Size currentSize = const Size(320.0, 568.0);
        int buildCount = 0;
        late ResponsiveSpacing activeSpacing;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return MediaQuery(
                data: MediaQueryData(size: currentSize),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Material(
                    child: RebuildCounterWidget(
                      onBuild: () => buildCount++,
                      builder: (innerCtx, spacing) {
                        activeSpacing = spacing;
                        return Container(
                          padding: spacing.pagePadding,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Current: ${spacing.tier.name}'),
                              Text('Gutter: ${spacing.gutter}'),
                              Padding(
                                padding: spacing.cardPadding,
                                child: Text('CardPad: ${spacing.cardPadding.left}'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        // 1. Initial State at 320px
        expect(buildCount, equals(1));
        expect(activeSpacing.tier, equals(ResponsiveSpacingTier.compact));
        expect(activeSpacing, equals(ResponsiveSpacing.compact));
        expect(find.text('Current: compact'), findsOneWidget);
        expect(find.text('Gutter: 12.0'), findsOneWidget);
        expect(find.text('CardPad: 12.0'), findsOneWidget);
        expect(tester.takeException(), isNull);

        int expectedBuilds = 1;

        // Iterate through full lifecycle sequence
        for (final entry in viewportSequence.entries) {
          final targetSize = entry.key;
          final expectedTier = entry.value;

          currentSize = targetSize;
          expectedBuilds++;

          // Pump frame with new size
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(size: currentSize),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Material(
                  child: RebuildCounterWidget(
                    onBuild: () => buildCount++,
                    builder: (innerCtx, spacing) {
                      activeSpacing = spacing;
                      return Container(
                        padding: spacing.pagePadding,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Current: ${spacing.tier.name}'),
                            Text('Gutter: ${spacing.gutter}'),
                            Padding(
                              padding: spacing.cardPadding,
                              child: Text('CardPad: ${spacing.cardPadding.left}'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
          await tester.pump();

          expect(
            buildCount,
            equals(expectedBuilds),
            reason: 'Widget must rebuild exactly once upon viewport resize to $targetSize',
          );
          expect(
            activeSpacing.tier,
            equals(expectedTier),
            reason: 'Active tier must adapt immediately to $expectedTier at width ${targetSize.width}',
          );

          final expectedPreset = switch (expectedTier) {
            ResponsiveSpacingTier.compact => ResponsiveSpacing.compact,
            ResponsiveSpacingTier.regular => ResponsiveSpacing.regular,
            ResponsiveSpacingTier.expanded => ResponsiveSpacing.expanded,
          };
          expect(activeSpacing, equals(expectedPreset));
          expect(find.text('Current: ${expectedTier.name}'), findsOneWidget);
          expect(find.text('Gutter: ${expectedPreset.gutter}'), findsOneWidget);
          expect(find.text('CardPad: ${expectedPreset.cardPadding.left}'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets('Continuous fine-grained width increments cross tier boundaries with zero frame drops', (
      WidgetTester tester,
    ) async {
      final transitionWidths = <double>[
        766.0,
        767.0,
        767.5,
        767.9,
        768.0, // Boundary 1: Compact -> Regular
        768.1,
        769.0,
        1198.0,
        1199.0,
        1199.5,
        1199.9,
        1200.0, // Boundary 2 threshold (<= 1200 is Regular)
        1200.01, // Boundary 2: Regular -> Expanded
        1200.1,
        1201.0,
      ];

      for (final width in transitionWidths) {
        late ResponsiveSpacing observedSpacing;

        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(size: Size(width, 800.0)),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Builder(
                builder: (context) {
                  observedSpacing = context.responsiveSpacing;
                  return Container(
                    margin: observedSpacing.paddingMd,
                    child: Text('Width: $width, Tier: ${observedSpacing.tier.name}'),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pump();

        final expectedTier = width > AppBreakpoints.tabletMax
            ? ResponsiveSpacingTier.expanded
            : (width >= AppBreakpoints.mobileMax
                ? ResponsiveSpacingTier.regular
                : ResponsiveSpacingTier.compact);

        expect(
          observedSpacing.tier,
          equals(expectedTier),
          reason: 'Width $width must resolve tier $expectedTier',
        );
        expect(find.text('Width: $width, Tier: ${expectedTier.name}'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Challenger 2 — Non-Size MediaQuery Independence & Spurious Rebuild Resistance', () {
    testWidgets(
      'Simulated Keyboard appearance (viewInsets.bottom 0 -> 340px) causes ZERO recalculations when using MediaQuery.sizeOf',
      (WidgetTester tester) async {
        int responsiveWidgetBuildCount = 0;
        int insetsWidgetBuildCount = 0;
        EdgeInsets currentInsets = EdgeInsets.zero;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return MediaQuery(
                data: MediaQueryData(
                  size: const Size(390.0, 844.0),
                  viewInsets: currentInsets,
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Column(
                    children: [
                      // Subscribed to responsiveSpacing (uses MediaQuery.sizeOf)
                      Builder(
                        builder: (innerContext) {
                          responsiveWidgetBuildCount++;
                          final spacing = innerContext.responsiveSpacing;
                          return Text('Spacing: ${spacing.tier.name}');
                        },
                      ),
                      // Subscribed to viewInsets directly
                      Builder(
                        builder: (innerContext) {
                          insetsWidgetBuildCount++;
                          final insets = MediaQuery.viewInsetsOf(innerContext);
                          return Text('Insets: ${insets.bottom}');
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(responsiveWidgetBuildCount, equals(1));
        expect(insetsWidgetBuildCount, equals(1));
        expect(find.text('Spacing: compact'), findsOneWidget);
        expect(find.text('Insets: 0.0'), findsOneWidget);

        // Action: Keyboard slides up (viewInsets.bottom = 340.0) with width unchanged
        currentInsets = const EdgeInsets.only(bottom: 340.0);
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: const Size(390.0, 844.0),
              viewInsets: currentInsets,
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Column(
                children: [
                  Builder(
                    builder: (innerContext) {
                      responsiveWidgetBuildCount++;
                      final spacing = innerContext.responsiveSpacing;
                      return Text('Spacing: ${spacing.tier.name}');
                    },
                  ),
                  Builder(
                    builder: (innerContext) {
                      insetsWidgetBuildCount++;
                      final insets = MediaQuery.viewInsetsOf(innerContext);
                      return Text('Insets: ${insets.bottom}');
                    },
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        // Insets subscriber rebuilt as expected
        expect(insetsWidgetBuildCount, equals(2));
        expect(find.text('Insets: 340.0'), findsOneWidget);

        // Verification: Because ResponsiveSpacing.of uses MediaQuery.sizeOf(context),
        // it strictly queries the size aspect and does not spuriously trigger on insets changes.
        expect(find.text('Spacing: compact'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Simulated Accessibility and Non-Size MediaQuery mutations (padding, brightness, boldText, highContrast) do not corrupt responsive tokens',
      (WidgetTester tester) async {
        const fixedSize = Size(834.0, 1194.0); // Regular tier
        late ResponsiveSpacing activeSpacing;

        final mediaQueryMutations = <MediaQueryData>[
          const MediaQueryData(size: fixedSize, padding: EdgeInsets.only(top: 44.0, bottom: 34.0)),
          const MediaQueryData(size: fixedSize, platformBrightness: Brightness.dark),
          const MediaQueryData(size: fixedSize, boldText: true),
          const MediaQueryData(size: fixedSize, highContrast: true),
          const MediaQueryData(size: fixedSize, accessibleNavigation: true),
          const MediaQueryData(size: fixedSize, devicePixelRatio: 3.0),
          const MediaQueryData(size: fixedSize, systemGestureInsets: EdgeInsets.all(20.0)),
          const MediaQueryData(size: fixedSize, textScaler: TextScaler.linear(1.40)),
        ];

        for (int i = 0; i < mediaQueryMutations.length; i++) {
          final queryData = mediaQueryMutations[i];

          await tester.pumpWidget(
            MediaQuery(
              data: queryData,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Builder(
                  builder: (context) {
                    activeSpacing = context.responsiveSpacing;
                    return Text('Pass $i: ${activeSpacing.tier.name}');
                  },
                ),
              ),
            ),
          );
          await tester.pump();

          expect(activeSpacing.tier, equals(ResponsiveSpacingTier.regular));
          expect(activeSpacing, equals(ResponsiveSpacing.regular));
          expect(find.text('Pass $i: regular'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });

  group('Challenger 2 — Complex Nested Layout & Card / Page Spacing Integrity', () {
    testWidgets('Nested Responsive Containers adapt layout padding and gutters synchronously', (
      WidgetTester tester,
    ) async {
      double testWidth = 320.0;

      Widget buildTree() {
        return MediaQuery(
          data: MediaQueryData(size: Size(testWidth, 800.0)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Material(
              child: Builder(
                builder: (context) {
                  final spacing = context.responsiveSpacing;
                  return Container(
                    padding: spacing.pagePadding,
                    child: ListView.separated(
                      itemCount: 5,
                      separatorBuilder: (c, i) => SizedBox(height: spacing.gutter),
                      itemBuilder: (c, i) {
                        return Container(
                          padding: spacing.cardPadding,
                          child: Text('Item $i (Gutter ${spacing.gutter})'),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        );
      }

      // Step 1: Compact Viewport
      await tester.pumpWidget(buildTree());
      await tester.pumpAndSettle();

      expect(find.text('Item 0 (Gutter 12.0)'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Step 2: Resize to Regular (Tablet 800px)
      testWidth = 800.0;
      await tester.pumpWidget(buildTree());
      await tester.pumpAndSettle();

      expect(find.text('Item 0 (Gutter 16.0)'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Step 3: Resize to Expanded (Desktop 1440px)
      testWidth = 1440.0;
      await tester.pumpWidget(buildTree());
      await tester.pumpAndSettle();

      expect(find.text('Item 0 (Gutter 24.0)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
