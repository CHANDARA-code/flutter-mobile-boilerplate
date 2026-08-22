import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/foundations/foundations.dart';
import 'package:repository_pattern/core/design_system/tokens/tokens.dart';
import '../../../helpers/design_system_test_helpers.dart';

void main() {
  group('Empirical Stress Harness: AppResponsiveLayout', () {
    testWidgets('Exact breakpoint boundary sub-pixel transitions (<768, 768.0, 1199.9, 1200.0, 1200.1)', (tester) async {
      const widget = AppResponsiveLayout(
        mobile: Text('Render: Mobile'),
        tablet: Text('Render: Tablet'),
        desktop: Text('Render: Desktop'),
      );

      // Mobile Boundary: 767.9
      await tester.pumpDesignSystemWidget(widget, surfaceSize: const Size(767.9, 800));
      expect(find.text('Render: Mobile'), findsOneWidget);
      expect(find.text('Render: Tablet'), findsNothing);
      expect(find.text('Render: Desktop'), findsNothing);

      // Tablet Lower Boundary: 768.0 exactly
      await tester.pumpDesignSystemWidget(widget, surfaceSize: const Size(768.0, 800));
      expect(find.text('Render: Tablet'), findsOneWidget);
      expect(find.text('Render: Mobile'), findsNothing);

      // Tablet Upper Boundary: 1199.9
      await tester.pumpDesignSystemWidget(widget, surfaceSize: const Size(1199.9, 800));
      expect(find.text('Render: Tablet'), findsOneWidget);

      // Desktop Lower Boundary: 1200.0 exactly
      await tester.pumpDesignSystemWidget(widget, surfaceSize: const Size(1200.0, 800));
      expect(find.text('Render: Desktop'), findsOneWidget);
      expect(find.text('Render: Tablet'), findsNothing);

      // Desktop Beyond: 1200.1
      await tester.pumpDesignSystemWidget(widget, surfaceSize: const Size(1200.1, 800));
      expect(find.text('Render: Desktop'), findsOneWidget);
    });

    testWidgets('Static helper methods evaluate correctly at mobile width 767.0', (tester) async {
      late BuildContext capturedContext;
      await tester.pumpDesignSystemWidget(
        Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox();
          },
        ),
        surfaceSize: const Size(767.0, 800),
      );

      expect(AppResponsiveLayout.isMobile(capturedContext), isTrue);
      expect(AppResponsiveLayout.isTablet(capturedContext), isFalse);
      expect(AppResponsiveLayout.isDesktop(capturedContext), isFalse);
      expect(AppResponsiveLayout.deviceType(capturedContext), equals(AppDeviceType.mobile));
      expect(
        AppResponsiveLayout.value<String>(
          context: capturedContext,
          mobile: 'val_mobile',
          tablet: 'val_tablet',
          desktop: 'val_desktop',
        ),
        equals('val_mobile'),
      );
    });

    testWidgets('Static helper methods evaluate correctly at tablet width 768.0', (tester) async {
      late BuildContext capturedContext;
      await tester.pumpDesignSystemWidget(
        Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox();
          },
        ),
        surfaceSize: const Size(768.0, 800),
      );

      expect(AppResponsiveLayout.isMobile(capturedContext), isFalse);
      expect(AppResponsiveLayout.isTablet(capturedContext), isTrue);
      expect(AppResponsiveLayout.isDesktop(capturedContext), isFalse);
      expect(AppResponsiveLayout.deviceType(capturedContext), equals(AppDeviceType.tablet));
      expect(
        AppResponsiveLayout.value<String>(
          context: capturedContext,
          mobile: 'val_mobile',
          tablet: 'val_tablet',
          desktop: 'val_desktop',
        ),
        equals('val_tablet'),
      );
    });

    testWidgets('Static helper methods evaluate correctly at desktop width 1200.0', (tester) async {
      late BuildContext capturedContext;
      await tester.pumpDesignSystemWidget(
        Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox();
          },
        ),
        surfaceSize: const Size(1200.0, 800),
      );

      expect(AppResponsiveLayout.isMobile(capturedContext), isFalse);
      expect(AppResponsiveLayout.isTablet(capturedContext), isFalse);
      expect(AppResponsiveLayout.isDesktop(capturedContext), isTrue);
      expect(AppResponsiveLayout.deviceType(capturedContext), equals(AppDeviceType.desktop));
      expect(
        AppResponsiveLayout.value<String>(
          context: capturedContext,
          mobile: 'val_mobile',
          tablet: 'val_tablet',
          desktop: 'val_desktop',
        ),
        equals('val_desktop'),
      );
    });

    testWidgets('Cascading fallback behavior when tablet or desktop are omitted', (tester) async {
      // Case 1: Desktop supplied, Tablet omitted -> on Tablet screen, falls back to Mobile
      await tester.pumpDesignSystemWidget(
        const AppResponsiveLayout(
          mobile: Text('Fallback: Mobile'),
          desktop: Text('Fallback: Desktop'),
        ),
        surfaceSize: const Size(800, 600),
      );
      expect(find.text('Fallback: Mobile'), findsOneWidget);

      // Case 2: Tablet supplied, Desktop omitted -> on Desktop screen, falls back to Tablet
      await tester.pumpDesignSystemWidget(
        const AppResponsiveLayout(
          mobile: Text('Fallback: Mobile'),
          tablet: Text('Fallback: Tablet'),
        ),
        surfaceSize: const Size(1400, 900),
      );
      expect(find.text('Fallback: Tablet'), findsOneWidget);
    });

    testWidgets('AppResponsiveLayout.builder evaluates constraints and device type dynamically', (tester) async {
      await tester.pumpDesignSystemWidget(
        AppResponsiveLayout.builder(
          builder: (context, constraints, type) {
            return Text('Builder width: ${constraints.maxWidth.toInt()}, type: ${type.name}');
          },
        ),
        surfaceSize: const Size(850, 700),
      );

      expect(find.text('Builder width: 850, type: tablet'), findsOneWidget);
    });
  });

  group('Empirical Stress Harness: AppGrid', () {
    testWidgets('Empty grid handling with shrinkWrap true returns SizedBox.shrink', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppGrid(
          shrinkWrap: true,
          children: [],
        ),
      );
      final shrinkSizedBox = tester.widget<SizedBox>(find.byType(SizedBox).first);
      expect(shrinkSizedBox.width, equals(0.0));
      expect(shrinkSizedBox.height, equals(0.0));
    });

    testWidgets('Empty grid handling with shrinkWrap false returns SizedBox.expand', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppGrid(
          shrinkWrap: false,
          children: [],
        ),
      );
      expect(find.byType(SizedBox), findsWidgets);
    });

    testWidgets('Invalid / zero / negative column overrides are clamped safely to minimum 1', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppGrid(
          crossAxisCount: 0,
          children: [
            Text('Item 1'),
            Text('Item 2'),
          ],
        ),
        surfaceSize: const Size(400, 600),
      );
      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Item 2'), findsOneWidget);

      final gridView = tester.widget<GridView>(find.byType(GridView));
      final delegate = gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, equals(1));
    });

    testWidgets('Responsive column calculations across mobile, tablet, and desktop viewports', (tester) async {
      final widget = AppGrid(
        mobileColumns: 1,
        tabletColumns: 3,
        desktopColumns: 6,
        children: List.generate(12, (i) => Text('Item $i')),
      );

      // Mobile
      await tester.pumpDesignSystemWidget(widget, surfaceSize: const Size(400, 800));
      var gridView = tester.widget<GridView>(find.byType(GridView));
      var delegate = gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, equals(1));

      // Tablet
      await tester.pumpDesignSystemWidget(widget, surfaceSize: const Size(800, 800));
      gridView = tester.widget<GridView>(find.byType(GridView));
      delegate = gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, equals(3));

      // Desktop
      await tester.pumpDesignSystemWidget(widget, surfaceSize: const Size(1300, 800));
      gridView = tester.widget<GridView>(find.byType(GridView));
      delegate = gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, equals(6));
    });

    testWidgets('Large dataset (100 items) with custom controller and mainAxisExtent scrolls properly', (tester) async {
      final controller = ScrollController();
      await tester.pumpDesignSystemWidget(
        AppGrid(
          controller: controller,
          crossAxisCount: 2,
          mainAxisExtent: 60.0,
          children: List.generate(100, (i) => SizedBox(height: 60, child: Text('Row $i'))),
        ),
        surfaceSize: const Size(400, 400),
      );

      expect(find.text('Row 0'), findsOneWidget);
      expect(find.text('Row 99'), findsNothing);

      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pump();

      expect(find.text('Row 0'), findsNothing);
      expect(find.text('Row 99'), findsWidgets);
    });
  });

  group('Empirical Stress Harness: AppSpacer', () {
    testWidgets('All 7 spacing presets produce correct sizing in vertical axis', (tester) async {
      const presets = [
        (AppSpacer.xxs(), AppSpacing.xxs),
        (AppSpacer.xs(), AppSpacing.xs),
        (AppSpacer.sm(), AppSpacing.sm),
        (AppSpacer.md(), AppSpacing.md),
        (AppSpacer.lg(), AppSpacing.lg),
        (AppSpacer.xl(), AppSpacing.xl),
        (AppSpacer.xxl(), AppSpacing.xxl),
      ];

      for (final preset in presets) {
        await tester.pumpDesignSystemWidget(preset.$1);
        final box = tester.widget<SizedBox>(
          find.descendant(
            of: find.byType(AppSpacer),
            matching: find.byType(SizedBox),
          ),
        );
        expect(box.height, equals(preset.$2));
        expect(box.width, isNull);
      }
    });

    testWidgets('All 7 spacing presets produce correct sizing in horizontal axis', (tester) async {
      const horizontalPresets = [
        (AppSpacer.xxs(axis: Axis.horizontal), AppSpacing.xxs),
        (AppSpacer.xs(axis: Axis.horizontal), AppSpacing.xs),
        (AppSpacer.sm(axis: Axis.horizontal), AppSpacing.sm),
        (AppSpacer.md(axis: Axis.horizontal), AppSpacing.md),
        (AppSpacer.lg(axis: Axis.horizontal), AppSpacing.lg),
        (AppSpacer.xl(axis: Axis.horizontal), AppSpacing.xl),
        (AppSpacer.xxl(axis: Axis.horizontal), AppSpacing.xxl),
      ];

      for (final preset in horizontalPresets) {
        await tester.pumpDesignSystemWidget(preset.$1);
        final box = tester.widget<SizedBox>(
          find.descendant(
            of: find.byType(AppSpacer),
            matching: find.byType(SizedBox),
          ),
        );
        expect(box.width, equals(preset.$2));
        expect(box.height, isNull);
      }
    });

    testWidgets('AppSpacer.flex renders Expanded with specified flex factors inside Flex', (tester) async {
      await tester.pumpDesignSystemWidget(
        const Row(
          children: [
            Text('Left'),
            AppSpacer.flex(2),
            Text('Right'),
          ],
        ),
      );

      final expanded = tester.widget<Expanded>(find.byType(Expanded));
      expect(expanded.flex, equals(2));
      expect(find.byType(ExcludeSemantics), findsWidgets);
    });
  });

  group('Empirical Stress Harness: AppDivider', () {
    testWidgets('Horizontal divider resolves dark theme cardBorder color dynamically', (tester) async {
      await tester.pumpDesignSystemWidget(const AppDivider(), themeMode: ThemeMode.dark);
      final divider = tester.widget<Divider>(find.byType(Divider));
      expect(divider.color, equals(AppColors.gray800));
    });

    testWidgets('Vertical divider resolves dark theme cardBorder color dynamically', (tester) async {
      await tester.pumpDesignSystemWidget(const AppDivider.vertical(), themeMode: ThemeMode.dark);
      final vDivider = tester.widget<VerticalDivider>(find.byType(VerticalDivider));
      expect(vDivider.color, equals(AppColors.gray800));
    });

    testWidgets('Dividers with labels support accessibility semantics and custom styling', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppDivider.withLabel('OR CONTINUE WITH'),
        themeMode: ThemeMode.dark,
      );

      expect(find.text('OR CONTINUE WITH'), findsOneWidget);
      expect(find.byType(Divider), findsNWidgets(2));

      final semantics = tester.widget<Semantics>(
        find.ancestor(
          of: find.text('OR CONTINUE WITH'),
          matching: find.byType(Semantics),
        ).first,
      );
      expect(semantics.properties.label, equals('OR CONTINUE WITH'));
    });
  });

  group('Empirical Stress Harness: AppSafeAreaWrapper', () {
    testWidgets('AppSafeAreaWrapper applies edge avoidance and background color fill', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSafeAreaWrapper.topOnly(
          backgroundColor: Colors.red,
          child: Text('Top Only Content'),
        ),
      );

      expect(find.text('Top Only Content'), findsOneWidget);
      final coloredBox = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(AppSafeAreaWrapper),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(coloredBox.color, equals(Colors.red));

      final safeArea = tester.widget<SafeArea>(find.byType(SafeArea));
      expect(safeArea.top, isTrue);
      expect(safeArea.bottom, isFalse);
      expect(safeArea.left, isFalse);
      expect(safeArea.right, isFalse);
    });
  });

  group('Empirical Stress Harness: AppAspectRatioContainer', () {
    testWidgets('Negative or zero aspect ratio falls back gracefully to 1.0', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppAspectRatioContainer(
          aspectRatio: -2.5,
          child: Text('Aspect Ratio Content'),
        ),
      );

      final aspect = tester.widget<AspectRatio>(find.byType(AspectRatio));
      expect(aspect.aspectRatio, equals(1.0));
      expect(find.text('Aspect Ratio Content'), findsOneWidget);
    });

    testWidgets('Standard aspect ratio presets evaluate to exact ratios', (tester) async {
      // Square
      await tester.pumpDesignSystemWidget(const AppAspectRatioContainer.square(child: SizedBox()));
      var aspect = tester.widget<AspectRatio>(find.byType(AspectRatio));
      expect(aspect.aspectRatio, equals(1.0));

      // Video
      await tester.pumpDesignSystemWidget(const AppAspectRatioContainer.video(child: SizedBox()));
      aspect = tester.widget<AspectRatio>(find.byType(AspectRatio));
      expect(aspect.aspectRatio, closeTo(16.0 / 9.0, 0.001));

      // Photo
      await tester.pumpDesignSystemWidget(const AppAspectRatioContainer.photo(child: SizedBox()));
      aspect = tester.widget<AspectRatio>(find.byType(AspectRatio));
      expect(aspect.aspectRatio, closeTo(4.0 / 3.0, 0.001));

      // Portrait
      await tester.pumpDesignSystemWidget(const AppAspectRatioContainer.portrait(child: SizedBox()));
      aspect = tester.widget<AspectRatio>(find.byType(AspectRatio));
      expect(aspect.aspectRatio, closeTo(9.0 / 16.0, 0.001));
    });
  });

  group('Empirical Stress Harness: AppStackBox', () {
    testWidgets('AppStackBox.glass applies BackdropFilter blur and overlay color', (tester) async {
      await tester.pumpDesignSystemWidget(
        AppStackBox.glass(
          blurRadius: 15.0,
          overlayColor: const Color(0x66000000),
          children: const [
            Text('Glass Layer 1'),
          ],
        ),
      );

      expect(find.text('Glass Layer 1'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
      final coloredBox = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(AppStackBox),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(coloredBox.color, equals(const Color(0x66000000)));
    });

    testWidgets('AppStackBox.overlay positions overlay over background cleanly', (tester) async {
      await tester.pumpDesignSystemWidget(
        AppStackBox.overlay(
          background: const ColoredBox(color: Colors.green, child: SizedBox(width: 100, height: 100)),
          overlay: const Text('Overlay Text'),
        ),
      );

      expect(find.text('Overlay Text'), findsOneWidget);
      final coloredBox = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(AppStackBox),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(coloredBox.color, equals(Colors.green));
    });
  });

  group('Empirical Stress Harness: AppSection', () {
    testWidgets('AppSection renders header slots, custom widgets, and responsive padding', (tester) async {
      // Mobile Viewport (<768)
      await tester.pumpDesignSystemWidget(
        const AppSection(
          title: 'Section Title',
          subtitle: 'Section Subtitle',
          trailing: Icon(Icons.chevron_right),
          showDivider: true,
          child: Text('Section Body'),
        ),
        surfaceSize: const Size(400, 600),
      );

      expect(find.text('Section Title'), findsOneWidget);
      expect(find.text('Section Subtitle'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      expect(find.text('Section Body'), findsOneWidget);
      expect(find.byType(AppDivider), findsOneWidget);

      final paddingWidget = tester.widget<Padding>(
        find.descendant(
          of: find.byType(AppSection),
          matching: find.byType(Padding),
        ).first,
      );
      expect(paddingWidget.padding, equals(AppSpacing.paddingMd));

      // Desktop Viewport (>=768)
      await tester.pumpDesignSystemWidget(
        const AppSection(
          title: 'Section Title',
          subtitle: 'Section Subtitle',
          child: Text('Section Body'),
        ),
        surfaceSize: const Size(1000, 600),
      );

      final desktopPadding = tester.widget<Padding>(
        find.descendant(
          of: find.byType(AppSection),
          matching: find.byType(Padding),
        ).first,
      );
      expect(desktopPadding.padding, equals(AppSpacing.paddingLg));
    });

    testWidgets('AppSection.card resolves theme colors in Dark Mode', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSection.card(
          title: 'Card Section',
          child: Text('Card Content'),
        ),
        themeMode: ThemeMode.dark,
      );

      expect(find.text('Card Section'), findsOneWidget);
      expect(find.text('Card Content'), findsOneWidget);

      final decoratedBox = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(AppSection),
          matching: find.byType(DecoratedBox),
        ).first,
      );
      final decoration = decoratedBox.decoration as BoxDecoration;
      expect(decoration.color, equals(AppColors.gray900));
      expect(decoration.border, isNotNull);
    });
  });
}
