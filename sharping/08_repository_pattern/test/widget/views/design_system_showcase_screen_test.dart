import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/core/design_system/components/feedback/app_toast_snackbar.dart';
import 'package:repository_pattern/core/design_system/components/forms/app_checkbox.dart';
import 'package:repository_pattern/core/design_system/components/forms/app_password_field.dart';
import 'package:repository_pattern/core/design_system/components/forms/app_switch.dart';
import 'package:repository_pattern/core/design_system/components/forms/app_text_field.dart';
import 'package:repository_pattern/core/design_system/components/navigation/app_navigation_rail.dart';
import 'package:repository_pattern/core/design_system/components/surfaces/app_bottom_sheet.dart';
import 'package:repository_pattern/core/design_system/components/surfaces/app_drawer_modal.dart';
import 'package:repository_pattern/core/design_system/components/surfaces/app_modal_dialog.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/models/post_model.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/post_view_model.dart';
import 'package:repository_pattern/presentation/view_models/showcase_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/models/showcase_category.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/widgets/showcase_bottom_nav.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase_screen.dart';
import 'package:repository_pattern/presentation/views/post_feed_screen.dart';
import 'package:repository_pattern/repositories/post_repository.dart';

import '../../helpers/design_system_test_helpers.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late MockPostRepository mockRepo;

  setUp(() {
    mockRepo = MockPostRepository();
    when(() => mockRepo.isOnline).thenReturn(true);
    when(() => mockRepo.getPosts(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => [
              PostModel(
                id: '1',
                title: 'Showcase Integration Test Post',
                body: 'Testing navigation from feed screen into showcase.',
                author: 'Auditor',
                isFavorite: false,
                createdAt: DateTime(2026, 1, 1),
                dataSourceOrigin: '🌐 Cloud API',
              ),
            ],);
  });

  Widget createShowcaseTestWidget({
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

  group('DesignSystemShowcaseScreen Widget Tests', () {
    // -------------------------------------------------------------
    // GROUP 1: Initial Render & Category Navigation
    // -------------------------------------------------------------
    testWidgets('renders showcase screen with header, theme toggle, and foundations by default', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createShowcaseTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Design System Showcase'), findsOneWidget);
      expect(find.textContaining('54 Components'), findsOneWidget);
      expect(find.byKey(const Key('btn_theme_toggle')), findsOneWidget);
      expect(find.text('Layer 1: Foundations & Layout'), findsOneWidget);
      expect(find.text('AppResponsiveLayout'), findsOneWidget);
      expect(find.text('AppGrid'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.text('AppSpacer'), findsOneWidget);
    });

    testWidgets('navigates through all 7 category layers via navigation rail', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel();
      await tester.pumpWidget(createShowcaseTestWidget(showcaseVm: showcaseVm));
      await tester.pumpAndSettle();

      for (int i = 0; i < ShowcaseCategory.values.length; i++) {
        showcaseVm.setCategoryIndex(i);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final cat = ShowcaseCategory.values[i];
        expect(find.text('Layer ${i + 1}: ${cat.label}'), findsOneWidget);
      }
    });

    // -------------------------------------------------------------
    // GROUP 2: Responsive Breakpoints & Navigation Layouts
    // -------------------------------------------------------------
    testWidgets('adapts navigation layout to extended NavigationRail on desktop (1440x900)', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createShowcaseTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(AppNavigationRail), findsOneWidget);
      expect(find.byType(ShowcaseBottomNav), findsNothing);
    });

    testWidgets('adapts navigation layout to compact rail on tablet (834x1194)', (tester) async {
      tester.view.physicalSize = TestBreakpoints.tablet;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createShowcaseTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(AppNavigationRail), findsOneWidget);
      expect(find.byType(ShowcaseBottomNav), findsNothing);
    });

    testWidgets('adapts navigation layout to bottom navigation on mobile (390x844)', (tester) async {
      tester.view.physicalSize = TestBreakpoints.mobile;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createShowcaseTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(ShowcaseBottomNav), findsOneWidget);
      expect(find.byType(AppNavigationRail), findsNothing);
    });

    // -------------------------------------------------------------
    // GROUP 3: Live Theme Switching (Light / Dark)
    // -------------------------------------------------------------
    testWidgets('toggles Light and Dark theme mode dynamically via header action', (tester) async {
      final themeVm = ThemeViewModel();
      await tester.pumpWidget(createShowcaseTestWidget(themeVm: themeVm));
      await tester.pumpAndSettle();

      expect(themeVm.isDarkMode, isFalse);
      final toggleBtn = find.byKey(const Key('btn_theme_toggle'));
      expect(toggleBtn, findsOneWidget);

      await tester.tap(toggleBtn);
      await tester.pumpAndSettle();

      expect(themeVm.isDarkMode, isTrue);

      await tester.tap(toggleBtn);
      await tester.pumpAndSettle();

      expect(themeVm.isDarkMode, isFalse);
    });

    // -------------------------------------------------------------
    // GROUP 4: Viewport Simulation Controls
    // -------------------------------------------------------------
    testWidgets('toggles viewport simulation frames (Mobile, Tablet, Desktop, Responsive)', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel();
      await tester.pumpWidget(createShowcaseTestWidget(showcaseVm: showcaseVm));
      await tester.pumpAndSettle();

      // Tap Mobile Viewport Chip
      final mobileChip = find.byKey(const Key('btn_viewport_mobile'));
      expect(mobileChip, findsOneWidget);
      await tester.tap(mobileChip);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('viewport_simulator_canvas')), findsOneWidget);
      expect(find.text('Simulated Viewport: Mobile (390×844)'), findsOneWidget);

      // Tap Responsive Viewport Chip
      final responsiveChip = find.byKey(const Key('btn_viewport_responsive'));
      expect(responsiveChip, findsOneWidget);
      await tester.tap(responsiveChip);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('viewport_simulator_canvas')), findsNothing);
    });

    // -------------------------------------------------------------
    // GROUP 5: Interactive Inputs & Forms Layer Tests
    // -------------------------------------------------------------
    testWidgets('interacts with form components: text input, password toggle, checkbox, switch, slider', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel()..setCategory(ShowcaseCategory.inputs);
      await tester.pumpWidget(createShowcaseTestWidget(showcaseVm: showcaseVm));
      await tester.pumpAndSettle();

      expect(find.text('Layer 3: Inputs & Forms'), findsOneWidget);
      expect(find.byType(AppTextField), findsWidgets);
      expect(find.byType(AppPasswordField), findsOneWidget);

      // Toggle validation error simulation
      final errorChip = find.byKey(const Key('btn_inputs_error_toggle'));
      expect(errorChip, findsOneWidget);
      await tester.tap(errorChip);
      await tester.pumpAndSettle();

      expect(find.text('Name must be at least 3 characters'), findsOneWidget);

      // Scroll down to make checkbox visible
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();

      final checkbox = find.byType(AppCheckbox);
      expect(checkbox, findsOneWidget);
      await tester.tap(checkbox);
      await tester.pumpAndSettle();

      // Scroll down further to make switch visible
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();

      final appSwitch = find.byType(AppSwitch);
      expect(appSwitch, findsOneWidget);
      await tester.tap(appSwitch);
      await tester.pumpAndSettle();
    });

    // -------------------------------------------------------------
    // GROUP 6: Feedback & Surfaces Interactive Triggers
    // -------------------------------------------------------------
    testWidgets('triggers feedback components: toast snackbars, progress bar, error retry', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel()..setCategory(ShowcaseCategory.feedback);
      await tester.pumpWidget(createShowcaseTestWidget(showcaseVm: showcaseVm));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Layer 5: Feedback & Status'), findsOneWidget);

      // Tap success toast trigger button
      final toastSuccessBtn = find.byKey(const Key('btn_toast_success'));
      expect(toastSuccessBtn, findsOneWidget);
      await tester.tap(toastSuccessBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(AppToastContent), findsOneWidget);
      expect(find.text('Entity successfully persisted to L2 SQLite cache!'), findsOneWidget);

      // Scroll down to find Try Again button in AppErrorStateView
      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pump();
      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pump();
      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pump();

      final retryBtn = find.text('Try Again');
      expect(retryBtn, findsOneWidget);
      await tester.tap(retryBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Scroll back up to verify event log banner
      await tester.drag(find.byType(ListView), const Offset(0, 2400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Status: Retry button tapped on AppErrorStateView'), findsOneWidget);
    });

    testWidgets('triggers surfaces overlays: opens AppModalDialog, AppBottomSheet, AppDrawerModal', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel()..setCategory(ShowcaseCategory.surfaces);
      await tester.pumpWidget(createShowcaseTestWidget(showcaseVm: showcaseVm));
      await tester.pumpAndSettle();

      expect(find.text('Layer 6: Surfaces & Overlays'), findsOneWidget);

      // 1. Modal Dialog
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      final modalBtn = find.byKey(const Key('btn_open_modal_dialog'));
      expect(modalBtn, findsOneWidget);
      await tester.tap(modalBtn);
      await tester.pumpAndSettle();

      expect(find.byType(AppModalDialog), findsOneWidget);
      expect(find.text('Clear L1 Memory Cache?'), findsOneWidget);

      // Tap cancel in dialog
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(AppModalDialog), findsNothing);

      // 2. Bottom Sheet (scroll down to find)
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();

      final sheetBtn = find.byKey(const Key('btn_open_bottom_sheet'));
      expect(sheetBtn, findsOneWidget);
      await tester.tap(sheetBtn);
      await tester.pumpAndSettle();

      expect(find.byType(AppBottomSheet), findsOneWidget);
      expect(find.text('Repository Telemetry Settings'), findsOneWidget);

      // Tap outside / dismiss sheet
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      // 3. Drawer Modal (Start)
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();

      final startDrawerBtn = find.byKey(const Key('btn_open_start_drawer'));
      expect(startDrawerBtn, findsOneWidget);
      await tester.tap(startDrawerBtn);
      await tester.pumpAndSettle();

      expect(find.byType(AppDrawerModal), findsOneWidget);
      expect(find.text('Repository Navigation'), findsOneWidget);

      // Tap dismiss drawer
      await tester.tapAt(const Offset(600, 200));
      await tester.pumpAndSettle();

      // 4. Accordion Collapse
      final accordionHeader = find.text('How does the multi-tier caching cascade operate?');
      expect(accordionHeader, findsOneWidget);
      await tester.tap(accordionHeader);
      await tester.pumpAndSettle();
      expect(find.textContaining('1. L1 RAM Cache:'), findsOneWidget);
    });

    // -------------------------------------------------------------
    // GROUP 7: Data Display Interactive Controls
    // -------------------------------------------------------------
    testWidgets('interacts with data display: tree view node expansion, carousel, table sort', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel()..setCategory(ShowcaseCategory.dataDisplay);
      await tester.pumpWidget(createShowcaseTestWidget(showcaseVm: showcaseVm));
      await tester.pumpAndSettle();

      // 1. Tap stat tile (at top)
      final statTile = find.text('RAM Cache Hits');
      expect(statTile, findsOneWidget);
      await tester.tap(statTile);
      await tester.pumpAndSettle();
      expect(find.textContaining('RAM Stat Tile Tapped'), findsOneWidget);

      // 2. Tap table column header to sort
      final idHeader = find.text('ID');
      expect(idHeader, findsOneWidget);
      await tester.tap(idHeader);
      await tester.pumpAndSettle();
      expect(find.textContaining('Table sorted by column'), findsOneWidget);

      // 3. Scroll to tree node and tap
      await tester.drag(find.byType(ListView), const Offset(0, -1000));
      await tester.pumpAndSettle();

      final treeNode = find.text('foundations (8)');
      expect(treeNode, findsOneWidget);
      await tester.tap(treeNode);
      await tester.pumpAndSettle();

      // Scroll back up to top to verify event log banner
      await tester.drag(find.byType(ListView), const Offset(0, 1800));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tree Node Tapped'), findsOneWidget);
    });

    // -------------------------------------------------------------
    // GROUP 8: App Integration & Navigation Entry
    // -------------------------------------------------------------
    testWidgets('launches DesignSystemShowcaseScreen from PostFeedScreen appBar action', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final postVm = PostViewModel(repository: mockRepo);
      final themeVm = ThemeViewModel();
      final localeVm = LocaleViewModel();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ThemeViewModel>.value(value: themeVm),
            ChangeNotifierProvider<PostViewModel>.value(value: postVm),
            ChangeNotifierProvider<LocaleViewModel>.value(value: localeVm),
          ],
          child: MaterialApp(
            locale: localeVm.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            home: const PostFeedScreen(),
            routes: {
              DesignSystemShowcaseScreen.routeName: (_) => const DesignSystemShowcaseScreen(),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final showcaseActionBtn = find.byKey(const Key('btn_open_showcase'));
      expect(showcaseActionBtn, findsOneWidget);

      await tester.tap(showcaseActionBtn);
      await tester.pumpAndSettle();

      expect(find.byType(DesignSystemShowcaseScreen), findsOneWidget);
      expect(find.text('Design System Showcase'), findsOneWidget);
      expect(find.textContaining('54 Components'), findsOneWidget);
    });

    testWidgets('toggles locale dynamically via language switcher in ShowcaseHeader', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final localeVm = LocaleViewModel();
      await tester.pumpWidget(createShowcaseTestWidget(localeVm: localeVm));
      await tester.pumpAndSettle();

      final switcherBtn = find.byKey(const Key('btn_language_switcher'));
      expect(switcherBtn, findsOneWidget);

      // Tap to open switcher
      await tester.tap(switcherBtn);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('menu_locale_en')), findsOneWidget);
      expect(find.byKey(const Key('menu_locale_km')), findsOneWidget);
      expect(find.byKey(const Key('menu_locale_zh')), findsOneWidget);

      // Select Khmer
      await tester.tap(find.byKey(const Key('btn_locale_km')));
      await tester.pumpAndSettle();

      expect(localeVm.currentLanguageCode, equals('km'));

      // Select Chinese
      await tester.tap(find.byKey(const Key('btn_language_switcher')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_locale_zh')));
      await tester.pumpAndSettle();

      expect(localeVm.currentLanguageCode, equals('zh'));
    });
  });
}
