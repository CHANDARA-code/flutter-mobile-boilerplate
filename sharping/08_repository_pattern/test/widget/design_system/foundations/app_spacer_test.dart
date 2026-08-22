import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/foundations/app_spacer.dart';
import 'package:repository_pattern/core/design_system/tokens/app_spacing.dart';
import '../../../helpers/design_system_test_helpers.dart';

void main() {
  group('AppSpacer Widget Tests', () {
    testWidgets('renders custom dimensional SizedBox', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSpacer(width: 50.0, height: 30.0),
      );

      final sizedBox = tester.widget<SizedBox>(find.byType(SizedBox));
      expect(sizedBox.width, 50.0);
      expect(sizedBox.height, 30.0);
    });

    testWidgets('AppSpacer.vertical renders with default and custom heights', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSpacer.vertical(),
      );
      var sizedBox = tester.widget<SizedBox>(find.byType(SizedBox));
      expect(sizedBox.height, AppSpacing.md);
      expect(sizedBox.width, isNull);

      await tester.pumpDesignSystemWidget(
        const AppSpacer.vertical(42.0),
      );
      sizedBox = tester.widget<SizedBox>(find.byType(SizedBox));
      expect(sizedBox.height, 42.0);
    });

    testWidgets('AppSpacer.horizontal renders with default and custom widths', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSpacer.horizontal(),
      );
      var sizedBox = tester.widget<SizedBox>(find.byType(SizedBox));
      expect(sizedBox.width, AppSpacing.md);
      expect(sizedBox.height, isNull);

      await tester.pumpDesignSystemWidget(
        const AppSpacer.horizontal(28.0),
      );
      sizedBox = tester.widget<SizedBox>(find.byType(SizedBox));
      expect(sizedBox.width, 28.0);
    });

    testWidgets('token-named constructors render exact dimensions for vertical axis', (tester) async {
      final tokens = <AppSpacer, double>{
        const AppSpacer.xxs(): AppSpacing.xxs,
        const AppSpacer.xs(): AppSpacing.xs,
        const AppSpacer.sm(): AppSpacing.sm,
        const AppSpacer.md(): AppSpacing.md,
        const AppSpacer.lg(): AppSpacing.lg,
        const AppSpacer.xl(): AppSpacing.xl,
        const AppSpacer.xxl(): AppSpacing.xxl,
      };

      for (final entry in tokens.entries) {
        await tester.pumpDesignSystemWidget(entry.key);
        final sizedBox = tester.widget<SizedBox>(find.byType(SizedBox));
        expect(sizedBox.height, entry.value);
        expect(sizedBox.width, isNull);
      }
    });

    testWidgets('token-named constructors render exact dimensions for horizontal axis', (tester) async {
      final tokens = <AppSpacer, double>{
        const AppSpacer.xxs(axis: Axis.horizontal): AppSpacing.xxs,
        const AppSpacer.xs(axis: Axis.horizontal): AppSpacing.xs,
        const AppSpacer.sm(axis: Axis.horizontal): AppSpacing.sm,
        const AppSpacer.md(axis: Axis.horizontal): AppSpacing.md,
        const AppSpacer.lg(axis: Axis.horizontal): AppSpacing.lg,
        const AppSpacer.xl(axis: Axis.horizontal): AppSpacing.xl,
        const AppSpacer.xxl(axis: Axis.horizontal): AppSpacing.xxl,
      };

      for (final entry in tokens.entries) {
        await tester.pumpDesignSystemWidget(entry.key);
        final sizedBox = tester.widget<SizedBox>(find.byType(SizedBox));
        expect(sizedBox.width, entry.value);
        expect(sizedBox.height, isNull);
      }
    });

    testWidgets('AppSpacer.flex renders Expanded with flex factor in Flex layout', (tester) async {
      await tester.pumpDesignSystemWidget(
        const Column(
          children: [
            Text('Top'),
            AppSpacer.flex(2),
            Text('Bottom'),
          ],
        ),
      );

      final expanded = tester.widget<Expanded>(find.byType(Expanded));
      expect(expanded.flex, 2);
    });

    testWidgets('is wrapped in ExcludeSemantics to prevent accessibility tree pollution', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSpacer.md(),
      );

      final excludeSemanticsFinder = find.descendant(
        of: find.byType(AppSpacer),
        matching: find.byType(ExcludeSemantics),
      );
      expect(excludeSemanticsFinder, findsOneWidget);
    });
  });
}
