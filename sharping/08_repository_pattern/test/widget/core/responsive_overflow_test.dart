import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/app.dart';
import 'package:repository_pattern/core/design_system/components/atoms/app_text.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/core/extensions/context_extensions.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/models/post_model.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/post_view_model.dart';
import 'package:repository_pattern/presentation/view_models/showcase_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/models/showcase_category.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase_screen.dart';
import 'package:repository_pattern/presentation/views/post_feed_screen.dart';
import 'package:repository_pattern/presentation/views/widgets/post_card_widget.dart';
import 'package:repository_pattern/repositories/post_repository.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockPostRepository mockPostRepository;

  final samplePosts = [
    PostModel(
      id: '1',
      title: 'Enterprise Architecture & Clean Design System in Flutter',
      body: 'Comprehensive guide covering multi-tier repository caching cascades, state isolation, and responsive UI scaling across diverse screen densities.',
      author: 'Senior Flutter Architect',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: '⚡ RAM Cache (L1)',
    ),
    PostModel(
      id: '2',
      title: 'Local Persistence & SQLite Disk Fallbacks',
      body: 'Offline-first database operations ensuring seamless user continuity during transient network disconnections.',
      author: 'Data Engineer',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 2),
      dataSourceOrigin: '💾 SQLite Disk (L2)',
    ),
    PostModel(
      id: '3',
      title: 'REST API Synchronization & Cloud Remote Gateway',
      body: 'High-throughput cloud data streaming with automated cache invalidation and telemetry monitoring.',
      author: 'Cloud Specialist',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 3),
      dataSourceOrigin: '🌐 Cloud API (L3)',
    ),
  ];

  setUp(() {
    mockPostRepository = MockPostRepository();
    when(() => mockPostRepository.isOnline).thenReturn(true);
    when(() => mockPostRepository.getPosts(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => samplePosts);
    when(() => mockPostRepository.clearMemoryCache()).thenAnswer((_) async {});
    when(() => mockPostRepository.toggleFavorite(any())).thenAnswer((_) async {});
    when(() => mockPostRepository.deletePost(any())).thenAnswer((_) async {});
  });

  Widget buildShowcaseHarness({
    required ShowcaseViewModel showcaseVm,
    ThemeViewModel? themeVm,
    LocaleViewModel? localeVm,
    Size surfaceSize = const Size(320.0, 640.0),
    TextScaler textScaler = const TextScaler.linear(1.40),
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeViewModel>.value(
          value: themeVm ?? ThemeViewModel(),
        ),
        ChangeNotifierProvider<ShowcaseViewModel>.value(
          value: showcaseVm,
        ),
        ChangeNotifierProvider<LocaleViewModel>.value(
          value: localeVm ?? LocaleViewModel(),
        ),
      ],
      child: Consumer2<ThemeViewModel, LocaleViewModel>(
        builder: (context, tvm, lvm, _) {
          return MediaQuery(
            data: MediaQueryData(
              size: surfaceSize,
              textScaler: textScaler,
            ),
            child: MaterialApp(
              locale: lvm.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: tvm.themeMode,
              home: const DesignSystemShowcaseScreen(),
            ),
          );
        },
      ),
    );
  }

  Widget buildPostFeedHarness({
    required PostRepository repository,
    ThemeViewModel? themeVm,
    LocaleViewModel? localeVm,
    PostViewModel? postVm,
    Size surfaceSize = const Size(320.0, 640.0),
    TextScaler textScaler = const TextScaler.linear(1.40),
  }) {
    final activePostVm = postVm ?? PostViewModel(repository: repository);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeViewModel>.value(
          value: themeVm ?? ThemeViewModel(),
        ),
        ChangeNotifierProvider<PostViewModel>.value(
          value: activePostVm,
        ),
        ChangeNotifierProvider<LocaleViewModel>.value(
          value: localeVm ?? LocaleViewModel(),
        ),
      ],
      child: Consumer2<ThemeViewModel, LocaleViewModel>(
        builder: (context, tvm, lvm, _) {
          return MediaQuery(
            data: MediaQueryData(
              size: surfaceSize,
              textScaler: textScaler,
            ),
            child: MaterialApp(
              locale: lvm.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: tvm.themeMode,
              home: const PostFeedScreen(),
            ),
          );
        },
      ),
    );
  }

  // =========================================================================
  // TEST GROUP 1: Extreme Narrow Viewport (320px) + Maximum Font Scale (1.4×)
  // across all 7 Showcase Category Tabs (all 54 components)
  // =========================================================================
  group('Test Group 1: Extreme Narrow Viewport (320px) + Maximum Font Scale (1.4×) Showcase Tabs', () {
    const narrowSize = Size(320.0, 640.0);
    const maxTextScaler = TextScaler.linear(1.40);

    for (final category in ShowcaseCategory.values) {
      testWidgets(
        'Category Tab [${category.id}] renders without RenderFlex overflow or exception at 320px x 1.4x scale',
        (WidgetTester tester) async {
          tester.view.physicalSize = narrowSize;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final showcaseVm = ShowcaseViewModel()..setCategory(category);

          await tester.pumpWidget(
            buildShowcaseHarness(
              showcaseVm: showcaseVm,
              surfaceSize: narrowSize,
              textScaler: maxTextScaler,
            ),
          );
          await tester.pumpAndSettle();

          // Verify header rendered cleanly
          expect(find.text('Design System Showcase'), findsOneWidget);
          expect(tester.takeException(), isNull);

          // Scroll through the entire section to lay out and paint all preview cards
          final listFinder = find.byType(ListView);
          expect(listFinder, findsWidgets);

          for (int scrollStep = 0; scrollStep < 8; scrollStep++) {
            await tester.drag(listFinder.first, const Offset(0, -400));
            await tester.pump(const Duration(milliseconds: 100));
            expect(
              tester.takeException(),
              isNull,
              reason: 'Overflow or exception on tab ${category.id} at scroll step $scrollStep',
            );
          }

          // Scroll back up to the top
          for (int scrollStep = 0; scrollStep < 8; scrollStep++) {
            await tester.drag(listFinder.first, const Offset(0, 400));
            await tester.pump(const Duration(milliseconds: 100));
            expect(
              tester.takeException(),
              isNull,
              reason: 'Overflow or exception on tab ${category.id} scrolling back up',
            );
          }
        },
      );
    }

    testWidgets(
      'Sequential interactive tab navigation across all 7 layers at 320px x 1.4x font scale has zero overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = narrowSize;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final showcaseVm = ShowcaseViewModel();
        await tester.pumpWidget(
          buildShowcaseHarness(
            showcaseVm: showcaseVm,
            surfaceSize: narrowSize,
            textScaler: maxTextScaler,
          ),
        );
        await tester.pumpAndSettle();

        for (int i = 0; i < ShowcaseCategory.values.length; i++) {
          showcaseVm.setCategoryIndex(i);
          await tester.pumpAndSettle();

          expect(showcaseVm.selectedCategoryIndex, i);
          expect(tester.takeException(), isNull);
          expect(find.textContaining('Layer ${i + 1}:'), findsOneWidget);

          // Drag down once to test partial layout in tab
          await tester.drag(find.byType(ListView).first, const Offset(0, -300));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      },
    );
  });

  // =========================================================================
  // TEST GROUP 2: PostFeedScreen at 320px × 1.4× scale
  // =========================================================================
  group('Test Group 2: PostFeedScreen at 320px x 1.4x font scale', () {
    const narrowSize = Size(320.0, 640.0);
    const maxTextScaler = TextScaler.linear(1.40);

    testWidgets('renders post cards, headers, buttons, and badges cleanly without overflow', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = narrowSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        buildPostFeedHarness(
          repository: mockPostRepository,
          surfaceSize: narrowSize,
          textScaler: maxTextScaler,
        ),
      );
      await tester.pumpAndSettle();

      // Assert zero exceptions on initial load
      expect(tester.takeException(), isNull);

      // Verify app bar title and elements render
      expect(find.text('Posts Feed'), findsOneWidget);
      expect(find.text('Online Mode (Cloud L3 Active)'), findsOneWidget);

      // Verify post cards render
      expect(find.text('Enterprise Architecture & Clean Design System in Flutter'), findsOneWidget);
      expect(find.text('Senior Flutter Architect'), findsOneWidget);
      expect(find.text('⚡ RAM Cache (L1)'), findsOneWidget);

      // Scroll through post list
      final listFinder = find.byType(ListView);
      expect(listFinder, findsOneWidget);

      await tester.drag(listFinder, const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(PostCardWidget), findsWidgets);

      // Scroll back up to top
      await tester.drag(listFinder, const Offset(0, 350));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Enterprise Architecture & Clean Design System in Flutter'), findsOneWidget);
    });

    testWidgets('interacts with search filter, offline toggle, and empty state without overflow', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = narrowSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        buildPostFeedHarness(
          repository: mockPostRepository,
          surfaceSize: narrowSize,
          textScaler: maxTextScaler,
        ),
      );
      await tester.pumpAndSettle();

      // 1. Toggle offline mode switch
      final switchFinder = find.byType(Switch);
      expect(switchFinder, findsOneWidget);
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(find.text('Offline Mode (Local L2 Disk Fallback)'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 2. Search for non-matching query to trigger empty state view
      final searchInputFinder = find.byType(TextField);
      expect(searchInputFinder, findsOneWidget);
      await tester.enterText(searchInputFinder, 'NonExistentQuery');
      await tester.pumpAndSettle();

      expect(find.text('No posts found.'), findsOneWidget);
      expect(find.text('Create your first post'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 3. Clear search query to restore list
      await tester.enterText(searchInputFinder, '');
      await tester.pumpAndSettle();
      expect(find.text('Enterprise Architecture & Clean Design System in Flutter'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  // =========================================================================
  // TEST GROUP 3: AppText at displayLarge Multi-Breakpoint × Scale Matrix (36 combinations)
  // =========================================================================
  group('Test Group 3: AppText displayLarge Multi-Breakpoint x Scale Factor x Locale Matrix (36 combinations)', () {
    const viewports = <String, double>{
      '320px (Narrow)': 320.0,
      '390px (Standard)': 390.0,
      '768px (Tablet)': 768.0,
      '1280px (Desktop)': 1280.0,
    };

    const scaleFactors = <String, double>{
      '0.85x (Min Clamped)': 0.85,
      '1.00x (Standard)': 1.00,
      '1.40x (Max Clamped)': 1.40,
    };

    const locales = <String, Locale>{
      'en (English)': Locale('en'),
      'km (Khmer)': Locale('km'),
      'zh (Chinese)': Locale('zh'),
    };

    for (final vpEntry in viewports.entries) {
      for (final scaleEntry in scaleFactors.entries) {
        for (final locEntry in locales.entries) {
          final vpName = vpEntry.key;
          final width = vpEntry.value;
          final scaleName = scaleEntry.key;
          final scale = scaleEntry.value;
          final locName = locEntry.key;
          final locale = locEntry.value;

          testWidgets(
            'Matrix [Viewport: $vpName, Scale: $scaleName, Locale: $locName] renders displayLarge within bounds',
            (WidgetTester tester) async {
              final surfaceSize = Size(width, 600.0);
              tester.view.physicalSize = surfaceSize;
              tester.view.devicePixelRatio = 1.0;
              addTearDown(tester.view.resetPhysicalSize);
              addTearDown(tester.view.resetDevicePixelRatio);

              final testHeadingText = switch (locale.languageCode) {
                'km' => 'ប្រព័ន្ធរចនាសម្ព័ន្ធសហគ្រាស enterprise design system',
                'zh' => '企业级响应式设计系统架构规范',
                _ => 'Enterprise Responsive UI Design System Architecture',
              };

              await tester.pumpWidget(
                MediaQuery(
                  data: MediaQueryData(
                    size: surfaceSize,
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: MaterialApp(
                    locale: locale,
                    supportedLocales: AppLocalizations.supportedLocales,
                    localizationsDelegates: AppLocalizations.localizationsDelegates,
                    theme: AppTheme.light,
                    home: Scaffold(
                      body: Container(
                        width: width,
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                testHeadingText,
                                variant: AppTextVariant.displayLarge,
                              ),
                              const SizedBox(height: 12.0),
                              const AppText(
                                'Subtitle body description text for multi-breakpoint matrix verification.',
                                variant: AppTextVariant.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();

              // Zero exceptions and zero RenderFlex overflow
              expect(tester.takeException(), isNull);

              // Assert text was found and rendered with positive bounded dimensions
              final headingFinder = find.text(testHeadingText);
              expect(headingFinder, findsOneWidget);

              final RenderBox renderBox = tester.renderObject(headingFinder);
              expect(renderBox.hasSize, isTrue);
              expect(renderBox.size.width, greaterThan(0.0));
              expect(renderBox.size.height, greaterThan(0.0));
              expect(renderBox.size.width, lessThanOrEqualTo(width));
            },
          );
        }
      }
    }
  });

  // =========================================================================
  // TEST GROUP 4: Root RepositoryApp Global Font-Scale Clamping
  // =========================================================================
  group('Test Group 4: Root RepositoryApp Global Font-Scale Clamping', () {
    testWidgets('clamps device accessibility scale 2.5x down to 1.40x at root RepositoryApp level', (
      WidgetTester tester,
    ) async {
      double? ambientScaleFactor;
      double? contextScaleFactor;
      TextScaler? activeTextScaler;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            textScaler: TextScaler.linear(2.50),
          ),
          child: RepositoryApp(
            home: Builder(
              builder: (context) {
                ambientScaleFactor = MediaQuery.textScalerOf(context).scale(1.0);
                contextScaleFactor = context.textScaleFactor;
                activeTextScaler = MediaQuery.textScalerOf(context);
                return const Scaffold(
                  body: Text('Accessibility 2.5x Clamping Check'),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(ambientScaleFactor, closeTo(1.40, 0.0001));
      expect(contextScaleFactor, closeTo(1.40, 0.0001));
      expect(activeTextScaler?.scale(16.0), closeTo(22.4, 0.001));
      expect(find.text('Accessibility 2.5x Clamping Check'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('clamps device accessibility scale 0.4x up to 0.85x at root RepositoryApp level', (
      WidgetTester tester,
    ) async {
      double? ambientScaleFactor;
      double? contextScaleFactor;
      TextScaler? activeTextScaler;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            textScaler: TextScaler.linear(0.40),
          ),
          child: RepositoryApp(
            home: Builder(
              builder: (context) {
                ambientScaleFactor = MediaQuery.textScalerOf(context).scale(1.0);
                contextScaleFactor = context.textScaleFactor;
                activeTextScaler = MediaQuery.textScalerOf(context);
                return const Scaffold(
                  body: Text('Accessibility 0.4x Clamping Check'),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(ambientScaleFactor, closeTo(0.85, 0.0001));
      expect(contextScaleFactor, closeTo(0.85, 0.0001));
      expect(activeTextScaler?.scale(16.0), closeTo(13.6, 0.001));
      expect(find.text('Accessibility 0.4x Clamping Check'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('preserves exact lower boundary (0.85x) and upper boundary (1.40x)', (
      WidgetTester tester,
    ) async {
      double? scaleAtLower;
      double? scaleAtUpper;

      // Lower boundary
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            textScaler: TextScaler.linear(0.85),
          ),
          child: RepositoryApp(
            home: Builder(
              builder: (context) {
                scaleAtLower = context.textScaleFactor;
                return const Scaffold(body: Text('Lower'));
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(scaleAtLower, closeTo(0.85, 0.0001));

      // Upper boundary
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            textScaler: TextScaler.linear(1.40),
          ),
          child: RepositoryApp(
            home: Builder(
              builder: (context) {
                scaleAtUpper = context.textScaleFactor;
                return const Scaffold(body: Text('Upper'));
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(scaleAtUpper, closeTo(1.40, 0.0001));
    });
  });
}
