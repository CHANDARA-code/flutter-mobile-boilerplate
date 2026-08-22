import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/core/design_system/components/navigation/app_navigation_rail.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/showcase_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/models/showcase_category.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/models/viewport_mode.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/widgets/showcase_bottom_nav.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase_screen.dart';

Widget createShowcaseHarness({
  ThemeViewModel? themeVm,
  ShowcaseViewModel? showcaseVm,
  LocaleViewModel? localeVm,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<ThemeViewModel>.value(
        value: themeVm ?? ThemeViewModel(),
      ),
      ChangeNotifierProvider<ShowcaseViewModel>.value(
        value: showcaseVm ?? ShowcaseViewModel(),
      ),
      ChangeNotifierProvider<LocaleViewModel>.value(
        value: localeVm ?? LocaleViewModel(),
      ),
    ],
    child: Consumer2<ThemeViewModel, LocaleViewModel>(
      builder: (context, tvm, lvm, _) {
        return MaterialApp(
          locale: lvm.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: tvm.themeMode,
          home: const DesignSystemShowcaseScreen(),
        );
      },
    ),
  );
}

void main() {
  group('Adversarial Viewport & Layout Stress Verification', () {
    // -----------------------------------------------------------------------
    // TEST SUITE 1: Responsive Breakpoints & Adaptive Navigation Switcher
    // -----------------------------------------------------------------------
    testWidgets('properly switches between BottomNav and NavigationRail across breakpoint boundaries', (tester) async {
      final boundarySizes = <Size, bool>{
        const Size(320.0, 568.0): true,   // Mobile (<768px) -> BottomNav
        const Size(390.0, 844.0): true,   // Mobile (<768px) -> BottomNav
        const Size(767.0, 1024.0): true,  // Mobile boundary (<768px) -> BottomNav
        const Size(768.0, 1024.0): false, // Tablet boundary (>=768px) -> NavigationRail
        const Size(834.0, 1194.0): false, // Tablet (768-1200px) -> NavigationRail
        const Size(1199.0, 900.0): false, // Tablet boundary (<1200px) -> NavigationRail
        const Size(1200.0, 900.0): false, // Desktop boundary (>=1200px) -> NavigationRail (Extended)
        const Size(1440.0, 900.0): false, // Desktop (>=1200px) -> NavigationRail (Extended)
        const Size(1920.0, 1080.0): false, // FHD Desktop -> NavigationRail (Extended)
        const Size(3840.0, 2160.0): false, // 4K Ultrawide -> NavigationRail (Extended)
      };

      for (final entry in boundarySizes.entries) {
        tester.view.physicalSize = entry.key;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(createShowcaseHarness());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        if (entry.value) {
          expect(find.byType(ShowcaseBottomNav), findsOneWidget, reason: 'Expected BottomNav on width ${entry.key.width}');
          expect(find.byType(AppNavigationRail), findsNothing);
        } else {
          expect(find.byType(AppNavigationRail), findsOneWidget, reason: 'Expected NavigationRail on width ${entry.key.width}');
          expect(find.byType(ShowcaseBottomNav), findsNothing);
        }
      }

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // -----------------------------------------------------------------------
    // TEST SUITE 2: Dynamic Window Resizing
    // -----------------------------------------------------------------------
    testWidgets('dynamically reconfigures layout across continuous size transitions', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createShowcaseHarness());
      await tester.pumpAndSettle();

      expect(find.byType(AppNavigationRail), findsOneWidget);

      // Shrink to mobile
      tester.view.physicalSize = const Size(390, 844);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ShowcaseBottomNav), findsOneWidget);
      expect(find.byType(AppNavigationRail), findsNothing);

      // Expand to tablet
      tester.view.physicalSize = const Size(834, 1194);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(AppNavigationRail), findsOneWidget);
      expect(find.byType(ShowcaseBottomNav), findsNothing);

      // Expand to desktop 4K
      tester.view.physicalSize = const Size(3840, 2160);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(AppNavigationRail), findsOneWidget);
      expect(find.byType(ShowcaseBottomNav), findsNothing);
    });

    // -----------------------------------------------------------------------
    // TEST SUITE 3: Rapid Theme Toggling Stress
    // -----------------------------------------------------------------------
    testWidgets('sustains rapid consecutive Light/Dark theme switching without unmounted errors', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final themeVm = ThemeViewModel();
      final showcaseVm = ShowcaseViewModel();
      await tester.pumpWidget(createShowcaseHarness(themeVm: themeVm, showcaseVm: showcaseVm));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final toggleBtn = find.byKey(const Key('btn_theme_toggle'));
      expect(toggleBtn, findsOneWidget);

      for (int i = 0; i < 20; i++) {
        await tester.tap(toggleBtn);
        if (i % 3 == 0) {
          showcaseVm.setCategoryIndex(i % ShowcaseCategory.values.length);
        }
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(find.text('Design System Showcase'), findsOneWidget);
    });

    // -----------------------------------------------------------------------
    // TEST SUITE 4: Viewport Simulation Mode Transitions
    // -----------------------------------------------------------------------
    testWidgets('cycles through all ViewportMode presets and verifies simulator canvas toggle', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel();
      await tester.pumpWidget(createShowcaseHarness(showcaseVm: showcaseVm));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      for (final mode in ViewportMode.values) {
        final chipKey = Key('btn_viewport_${mode.name}');
        final chipFinder = find.byKey(chipKey);
        expect(chipFinder, findsOneWidget);

        await tester.tap(chipFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        if (mode.isConstrained) {
          expect(find.byKey(const Key('viewport_simulator_canvas')), findsOneWidget);
          expect(find.textContaining('Simulated Viewport: ${mode.label}'), findsOneWidget);

          final exitBtn = find.text('Exit Simulator');
          if (exitBtn.evaluate().isNotEmpty) {
            await tester.tap(exitBtn);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 100));
            expect(showcaseVm.viewportMode, ViewportMode.responsive);
          }
        } else {
          expect(find.byKey(const Key('viewport_simulator_canvas')), findsNothing);
        }
      }
    });

    // -----------------------------------------------------------------------
    // TEST SUITE 5: Search Filter Robustness
    // -----------------------------------------------------------------------
    testWidgets('handles rapid search query updates and unicode characters cleanly', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel();
      await tester.pumpWidget(createShowcaseHarness(showcaseVm: showcaseVm));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final searchInput = find.byKey(const Key('input_showcase_search'));
      expect(searchInput, findsOneWidget);

      final testQueries = [
        'Button',
        'App',
        '🚀🔥 Cache & Persistence',
        '!@#\$%^&*()_+{}[]:;"\'<>,.?/~`',
        'A very long search query designed to stress test text rendering inside the search input box without crashing or overflowing',
        '',
      ];

      for (final q in testQueries) {
        await tester.enterText(searchInput, q);
        await tester.pump(const Duration(milliseconds: 20));
      }

      expect(showcaseVm.searchFilter, isEmpty);
    });
  });
}
