import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/foundations/app_divider.dart';
import 'package:repository_pattern/core/design_system/tokens/app_colors.dart';
import '../../../helpers/design_system_test_helpers.dart';

void main() {
  group('AppDivider Widget Tests', () {
    testWidgets('renders horizontal divider with default cardBorder in light mode', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppDivider(),
        themeMode: ThemeMode.light,
      );
      final divider = tester.widget<Divider>(find.byType(Divider));
      expect(divider.color, AppColors.gray200);
      expect(divider.thickness, 1.0);
    });

    testWidgets('renders horizontal divider with default cardBorder in dark mode', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppDivider(),
        themeMode: ThemeMode.dark,
      );
      final divider = tester.widget<Divider>(find.byType(Divider));
      expect(divider.color, AppColors.gray800);
      expect(divider.thickness, 1.0);
    });

    testWidgets('renders horizontal divider with custom thickness, indent, and color', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppDivider(
          thickness: 3.0,
          indent: 16.0,
          endIndent: 24.0,
          color: Colors.red,
          spacing: 8.0,
        ),
      );

      final divider = tester.widget<Divider>(find.byType(Divider));
      expect(divider.thickness, 3.0);
      expect(divider.indent, 16.0);
      expect(divider.endIndent, 24.0);
      expect(divider.color, Colors.red);

      final padding = tester.widget<Padding>(find.byType(Padding).first);
      expect(padding.padding, const EdgeInsets.symmetric(vertical: 8.0));
    });

    testWidgets('renders vertical divider with AppDivider.vertical', (tester) async {
      await tester.pumpDesignSystemWidget(
        const SizedBox(
          height: 100.0,
          child: AppDivider.vertical(
            thickness: 2.0,
            indent: 4.0,
            endIndent: 6.0,
            spacing: 10.0,
          ),
        ),
      );

      final divider = tester.widget<VerticalDivider>(find.byType(VerticalDivider));
      expect(divider.thickness, 2.0);
      expect(divider.indent, 4.0);
      expect(divider.endIndent, 6.0);

      final padding = tester.widget<Padding>(find.byType(Padding).first);
      expect(padding.padding, const EdgeInsets.symmetric(horizontal: 10.0));
    });

    testWidgets('renders horizontal divider with label', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppDivider.withLabel('OR CONTINUE WITH'),
      );

      expect(find.text('OR CONTINUE WITH'), findsOneWidget);
      expect(find.byType(Divider), findsNWidgets(2));
      expect(find.byType(Row), findsOneWidget);
    });

    testWidgets('renders vertical divider with label', (tester) async {
      await tester.pumpDesignSystemWidget(
        const SizedBox(
          height: 200.0,
          child: AppDivider(
            axis: Axis.vertical,
            label: 'SECTION',
          ),
        ),
      );

      expect(find.text('SECTION'), findsOneWidget);
      expect(find.byType(VerticalDivider), findsNWidgets(2));
      expect(find.byType(RotatedBox), findsOneWidget);
    });

    testWidgets('attaches separator semantics to divider', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppDivider.withLabel('DIVIDER LABEL'),
      );

      final semanticsFinder = find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.label == 'DIVIDER LABEL',
      );
      expect(semanticsFinder, findsOneWidget);
    });
  });
}
