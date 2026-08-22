import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/foundations/app_grid.dart';
import 'package:repository_pattern/core/design_system/tokens/app_spacing.dart';
import '../../../helpers/design_system_test_helpers.dart';

void main() {
  group('AppGrid Widget Tests', () {
    testWidgets('renders all child items when shrinkWrapped', (tester) async {
      await tester.pumpDesignSystemWidget(
        AppGrid(
          shrinkWrap: true,
          children: List.generate(4, (i) => Text('Item $i')),
        ),
        surfaceSize: TestBreakpoints.desktop,
      );

      for (var i = 0; i < 4; i++) {
        expect(find.text('Item $i'), findsOneWidget);
      }
    });

    testWidgets('adapts crossAxisCount to responsive breakpoints (1 mobile, 2 tablet, 4 desktop)', (tester) async {
      final children = List.generate(4, (i) => Text('Item $i'));

      // Mobile: 1 column
      await tester.pumpDesignSystemWidget(
        AppGrid(children: children),
        surfaceSize: TestBreakpoints.mobile,
      );
      GridView grid = tester.widget<GridView>(find.byType(GridView));
      var delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 1);

      // Tablet: 2 columns
      await tester.pumpDesignSystemWidget(
        AppGrid(children: children),
        surfaceSize: TestBreakpoints.tablet,
      );
      grid = tester.widget<GridView>(find.byType(GridView));
      delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 2);

      // Desktop: 4 columns
      await tester.pumpDesignSystemWidget(
        AppGrid(children: children),
        surfaceSize: TestBreakpoints.desktop,
      );
      grid = tester.widget<GridView>(find.byType(GridView));
      delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 4);
    });

    testWidgets('explicit crossAxisCount overrides responsive calculation', (tester) async {
      await tester.pumpDesignSystemWidget(
        AppGrid(
          crossAxisCount: 3,
          children: List.generate(6, (i) => Text('Item $i')),
        ),
        surfaceSize: TestBreakpoints.desktop,
      );

      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 3);
    });

    testWidgets('custom responsive columns are respected', (tester) async {
      final children = [const Text('A'), const Text('B')];

      await tester.pumpDesignSystemWidget(
        AppGrid(
          mobileColumns: 2,
          tabletColumns: 3,
          desktopColumns: 6,
          children: children,
        ),
        surfaceSize: TestBreakpoints.mobile,
      );
      var grid = tester.widget<GridView>(find.byType(GridView));
      var delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 2);

      await tester.pumpDesignSystemWidget(
        AppGrid(
          mobileColumns: 2,
          tabletColumns: 3,
          desktopColumns: 6,
          children: children,
        ),
        surfaceSize: TestBreakpoints.tablet,
      );
      grid = tester.widget<GridView>(find.byType(GridView));
      delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 3);

      await tester.pumpDesignSystemWidget(
        AppGrid(
          mobileColumns: 2,
          tabletColumns: 3,
          desktopColumns: 6,
          children: children,
        ),
        surfaceSize: TestBreakpoints.desktop,
      );
      grid = tester.widget<GridView>(find.byType(GridView));
      delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 6);
    });

    testWidgets('applies spacing, runSpacing, childAspectRatio, and mainAxisExtent', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppGrid(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.xl,
          childAspectRatio: 1.5,
          mainAxisExtent: 120.0,
          children: [Text('Item 1'), Text('Item 2')],
        ),
        surfaceSize: TestBreakpoints.mobile,
      );

      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisSpacing, AppSpacing.lg);
      expect(delegate.mainAxisSpacing, AppSpacing.xl);
      expect(delegate.childAspectRatio, 1.5);
      expect(delegate.mainAxisExtent, 120.0);
    });

    testWidgets('handles empty children list gracefully without throwing', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppGrid(
          shrinkWrap: true,
          children: [],
        ),
        surfaceSize: TestBreakpoints.mobile,
      );
      expect(find.byType(SizedBox), findsWidgets);
      expect(find.byType(GridView), findsNothing);

      await tester.pumpDesignSystemWidget(
        const AppGrid(
          shrinkWrap: false,
          children: [],
        ),
        surfaceSize: TestBreakpoints.mobile,
      );
      expect(find.byType(SizedBox), findsWidgets);
    });

    testWidgets('passes shrinkWrap, physics, padding, and controller', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);

      await tester.pumpDesignSystemWidget(
        AppGrid(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          controller: controller,
          children: const [Text('One'), Text('Two')],
        ),
        surfaceSize: TestBreakpoints.mobile,
      );

      final grid = tester.widget<GridView>(find.byType(GridView));
      expect(grid.shrinkWrap, isTrue);
      expect(grid.physics, isA<NeverScrollableScrollPhysics>());
      expect(grid.padding, const EdgeInsets.all(AppSpacing.md));
      expect(grid.controller, controller);
    });
  });
}
