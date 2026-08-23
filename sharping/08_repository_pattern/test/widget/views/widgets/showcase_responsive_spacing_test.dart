import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/core/design_system/tokens/app_responsive_spacing.dart';
import 'package:repository_pattern/core/design_system/tokens/app_spacing.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/showcase_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/models/viewport_mode.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/sections/atoms_section.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/sections/data_display_section.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/sections/feedback_section.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/sections/foundations_section.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/sections/inputs_section.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/sections/navigation_section.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/sections/surfaces_section.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/widgets/component_preview_card.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/widgets/showcase_header.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/widgets/viewport_simulator_frame.dart';

Widget _buildTestApp(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<ThemeViewModel>(create: (_) => ThemeViewModel()),
      ChangeNotifierProvider<ShowcaseViewModel>(
        create: (_) => ShowcaseViewModel(),
      ),
      ChangeNotifierProvider<LocaleViewModel>(create: (_) => LocaleViewModel()),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('Showcase Sections Responsive Spacing Widget Tests', () {
    const compactSize = Size(400, 800);
    const regularSize = Size(900, 800);
    const expandedSize = Size(1400, 900);

    testWidgets('FoundationsSection root ListView padding scales across tiers',
        (tester) async {
      tester.view.physicalSize = compactSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Compact (<768px)
      await tester.pumpWidget(_buildTestApp(const FoundationsSection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      ListView listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.compact.pagePadding));

      // Regular (768-1200px)
      tester.view.physicalSize = regularSize;
      await tester.pumpWidget(_buildTestApp(const FoundationsSection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.regular.pagePadding));

      // Expanded (>1200px)
      tester.view.physicalSize = expandedSize;
      await tester.pumpWidget(_buildTestApp(const FoundationsSection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.expanded.pagePadding));
    });

    testWidgets('AtomsSection root ListView padding scales across tiers',
        (tester) async {
      tester.view.physicalSize = compactSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp(const AtomsSection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      ListView listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.compact.pagePadding));

      tester.view.physicalSize = expandedSize;
      await tester.pumpWidget(_buildTestApp(const AtomsSection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.expanded.pagePadding));
    });

    testWidgets('InputsSection root ListView padding scales across tiers',
        (tester) async {
      tester.view.physicalSize = compactSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp(const InputsSection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      ListView listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.compact.pagePadding));

      tester.view.physicalSize = regularSize;
      await tester.pumpWidget(_buildTestApp(const InputsSection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.regular.pagePadding));
    });

    testWidgets('NavigationSection root ListView padding scales across tiers',
        (tester) async {
      tester.view.physicalSize = compactSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp(const NavigationSection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      ListView listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.compact.pagePadding));

      tester.view.physicalSize = expandedSize;
      await tester.pumpWidget(_buildTestApp(const NavigationSection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.expanded.pagePadding));
    });

    testWidgets('FeedbackSection root ListView padding scales across tiers',
        (tester) async {
      tester.view.physicalSize = compactSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp(const FeedbackSection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      ListView listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.compact.pagePadding));

      tester.view.physicalSize = regularSize;
      await tester.pumpWidget(_buildTestApp(const FeedbackSection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.regular.pagePadding));
    });

    testWidgets('SurfacesSection root ListView padding scales across tiers',
        (tester) async {
      tester.view.physicalSize = compactSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp(const SurfacesSection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      ListView listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.compact.pagePadding));

      tester.view.physicalSize = expandedSize;
      await tester.pumpWidget(_buildTestApp(const SurfacesSection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.expanded.pagePadding));
    });

    testWidgets('DataDisplaySection root ListView padding scales across tiers',
        (tester) async {
      tester.view.physicalSize = compactSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp(const DataDisplaySection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      ListView listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.compact.pagePadding));

      tester.view.physicalSize = regularSize;
      await tester.pumpWidget(_buildTestApp(const DataDisplaySection()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      listView = tester.widget(find.byType(ListView).first);
      expect(listView.padding, equals(ResponsiveSpacing.regular.pagePadding));
    });
  });

  group('Showcase Presentation Widgets Responsive Spacing Tests', () {
    const compactSize = Size(400, 800);
    const expandedSize = Size(1400, 900);

    testWidgets(
        'ComponentPreviewCard applies responsive margin and card padding',
        (tester) async {
      tester.view.physicalSize = compactSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Compact
      await tester.pumpWidget(
        _buildTestApp(
          const ComponentPreviewCard(
            title: 'Test Card',
            description: 'Test description',
            child: Text('Card Content'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      Container cardContainer = tester.widget(find.byType(Container).first);
      expect(
        cardContainer.margin,
        equals(EdgeInsets.only(bottom: ResponsiveSpacing.compact.lg)),
      );

      // Expanded
      tester.view.physicalSize = expandedSize;
      await tester.pumpWidget(
        _buildTestApp(
          const ComponentPreviewCard(
            title: 'Test Card',
            description: 'Test description',
            child: Text('Card Content'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      cardContainer = tester.widget(find.byType(Container).first);
      expect(
        cardContainer.margin,
        equals(EdgeInsets.only(bottom: ResponsiveSpacing.expanded.lg)),
      );
    });

    testWidgets(
        'ViewportSimulatorFrame applies responsive page padding to scroll canvas',
        (tester) async {
      tester.view.physicalSize = compactSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Compact
      await tester.pumpWidget(
        _buildTestApp(
          const ViewportSimulatorFrame(
            mode: ViewportMode.mobile,
            child: Text('Canvas Content'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      SingleChildScrollView scrollView =
          tester.widget(find.byType(SingleChildScrollView));
      expect(scrollView.padding, equals(ResponsiveSpacing.compact.pagePadding));

      // Expanded
      tester.view.physicalSize = expandedSize;
      await tester.pumpWidget(
        _buildTestApp(
          const ViewportSimulatorFrame(
            mode: ViewportMode.mobile,
            child: Text('Canvas Content'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      scrollView = tester.widget(find.byType(SingleChildScrollView));
      expect(
        scrollView.padding,
        equals(ResponsiveSpacing.expanded.pagePadding),
      );
    });

    testWidgets('ShowcaseHeader applies correct padding to top container',
        (tester) async {
      tester.view.physicalSize = compactSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // ShowcaseHeader uses static AppSpacing tokens (sm=8, xs=4) for its top container.
      await tester.pumpWidget(_buildTestApp(const ShowcaseHeader()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final Container headerContainer =
          tester.widget(find.byType(Container).first);
      expect(
        headerContainer.padding,
        equals(
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm, // 8.0
            vertical: AppSpacing.xs, // 4.0
          ),
        ),
      );

      // Padding is static regardless of viewport — verify same on expanded width.
      tester.view.physicalSize = expandedSize;
      await tester.pumpWidget(_buildTestApp(const ShowcaseHeader()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final Container headerContainerExpanded =
          tester.widget(find.byType(Container).first);
      expect(
        headerContainerExpanded.padding,
        equals(
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm, // 8.0
            vertical: AppSpacing.xs, // 4.0
          ),
        ),
      );
    });
  });
}
