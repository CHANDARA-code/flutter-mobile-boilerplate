import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/foundations/app_divider.dart';
import 'package:repository_pattern/core/design_system/components/foundations/app_section.dart';
import 'package:repository_pattern/core/design_system/tokens/app_colors.dart';
import 'package:repository_pattern/core/design_system/tokens/app_spacing.dart';
import '../../../helpers/design_system_test_helpers.dart';

void main() {
  group('AppSection Widget Tests', () {
    testWidgets('renders title, subtitle, and child with semantic header', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSection(
          title: 'Account Settings',
          subtitle: 'Manage your profile and preferences',
          child: Text('Section Body'),
        ),
      );

      expect(find.text('Account Settings'), findsOneWidget);
      expect(find.text('Manage your profile and preferences'), findsOneWidget);
      expect(find.text('Section Body'), findsOneWidget);

      final headerFinder = find.byWidgetPredicate(
        (widget) => widget is Semantics && (widget.properties.header ?? false),
      );
      expect(headerFinder, findsOneWidget);
    });

    testWidgets('renders custom titleWidget, subtitleWidget, and trailing action', (tester) async {
      await tester.pumpDesignSystemWidget(
        AppSection(
          titleWidget: const Text('Custom Title'),
          subtitleWidget: const Text('Custom Subtitle'),
          trailing: IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
          child: const Text('Body Content'),
        ),
      );

      expect(find.text('Custom Title'), findsOneWidget);
      expect(find.text('Custom Subtitle'), findsOneWidget);
      expect(find.byType(IconButton), findsOneWidget);
    });

    testWidgets('omits header row when title, subtitle, and trailing are null', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSection(
          child: Text('Plain Section Body'),
        ),
      );

      expect(find.text('Plain Section Body'), findsOneWidget);
      expect(find.byType(Row), findsNothing);
    });

    testWidgets('adapts default padding responsively (paddingMd mobile, paddingLg tablet/desktop)', (tester) async {
      const section = AppSection(
        child: Text('Responsive Section'),
      );

      // Mobile
      await tester.pumpDesignSystemWidget(section, surfaceSize: TestBreakpoints.mobile);
      var paddingWidget = tester.widget<Padding>(find.byType(Padding).first);
      expect(paddingWidget.padding, AppSpacing.paddingMd);

      // Tablet
      await tester.pumpDesignSystemWidget(section, surfaceSize: TestBreakpoints.tablet);
      paddingWidget = tester.widget<Padding>(find.byType(Padding).first);
      expect(paddingWidget.padding, AppSpacing.paddingLg);

      // Desktop
      await tester.pumpDesignSystemWidget(section, surfaceSize: TestBreakpoints.desktop);
      paddingWidget = tester.widget<Padding>(find.byType(Padding).first);
      expect(paddingWidget.padding, AppSpacing.paddingLg);
    });

    testWidgets('renders AppDivider when showDivider is true', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSection(
          title: 'Section with Divider',
          showDivider: true,
          child: Text('Child content'),
        ),
      );

      expect(find.byType(AppDivider), findsOneWidget);
    });

    testWidgets('AppSection.card applies card container styling in light mode', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSection.card(
          title: 'Card Section',
          child: Text('Inside card'),
        ),
        themeMode: ThemeMode.light,
      );

      final decoratedBox = tester.widget<DecoratedBox>(find.byType(DecoratedBox).first);
      final decoration = decoratedBox.decoration as BoxDecoration;
      expect(decoration.color, AppColors.white);
      expect(decoration.border, Border.all(color: AppColors.gray200));
    });

    testWidgets('AppSection.card applies card container styling in dark mode', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSection.card(
          title: 'Card Section',
          child: Text('Inside card'),
        ),
        themeMode: ThemeMode.dark,
      );

      final decoratedBox = tester.widget<DecoratedBox>(find.byType(DecoratedBox).first);
      final decoration = decoratedBox.decoration as BoxDecoration;
      expect(decoration.color, AppColors.gray900);
      expect(decoration.border, Border.all(color: AppColors.gray800));
    });
  });
}
