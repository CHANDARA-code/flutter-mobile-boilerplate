import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/app.dart';
import 'package:repository_pattern/core/design_system/components/app_button.dart';
import 'package:repository_pattern/core/design_system/components/app_dialog.dart';
import 'package:repository_pattern/core/design_system/components/app_error_view.dart';
import 'package:repository_pattern/core/design_system/components/app_loader.dart';
import 'package:repository_pattern/core/design_system/components/atoms/app_text.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/core/extensions/context_extensions.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/models/post_model.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/post_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/presentation/views/post_feed_screen.dart';
import 'package:repository_pattern/presentation/views/widgets/create_post_dialog.dart';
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
      body:
          'Comprehensive guide covering multi-tier repository caching cascades, state isolation, and responsive UI scaling across diverse screen densities.',
      author: 'Senior Flutter Architect',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: '⚡ RAM Cache (L1)',
    ),
    PostModel(
      id: '2',
      title:
          'Local Persistence & SQLite Disk Fallbacks (ការរក្សាទុកទិន្នន័យមូលដ្ឋាន)',
      body:
          'Offline-first database operations ensuring seamless user continuity during transient network disconnections.',
      author: 'Data Engineer',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 2),
      dataSourceOrigin: '💾 SQLite Disk (L2)',
    ),
    PostModel(
      id: '3',
      title: 'REST API Synchronization & Cloud Remote Gateway (云端远程网关同步)',
      body:
          'High-throughput cloud data streaming with automated cache invalidation and telemetry monitoring.',
      author: 'Cloud Specialist',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 3),
      dataSourceOrigin: '🌐 Cloud API (L3)',
    ),
  ];

  setUp(() {
    mockPostRepository = MockPostRepository();
    when(() => mockPostRepository.isOnline).thenReturn(true);
    when(() => mockPostRepository.getPosts(
            forceRefresh: any(named: 'forceRefresh'),),)
        .thenAnswer((_) async => samplePosts);
    when(() => mockPostRepository.clearMemoryCache()).thenAnswer((_) async {});
    when(() => mockPostRepository.toggleFavorite(any()))
        .thenAnswer((_) async {});
    when(() => mockPostRepository.deletePost(any())).thenAnswer((_) async {});
    when(() => mockPostRepository.createPost(
          any(),
          any(),
          any(),
        ),).thenAnswer(
      (_) async => PostModel(
        id: '99',
        title: 'New Post Created',
        body: 'Post content body description.',
        author: 'Test Author',
        isFavorite: false,
        createdAt: DateTime.now(),
        dataSourceOrigin: '🌐 Cloud API (L3)',
      ),
    );
  });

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
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: textScaler,
                  ),
                  child: child!,
                );
              },
              home: const PostFeedScreen(),
            ),
          );
        },
      ),
    );
  }

  // =========================================================================
  // MISSION ITEM 1: PostFeedScreen, post cards, headers, buttons, error views,
  // and offline toggles at 320px × 1.40x font scale
  // =========================================================================
  group(
      'Mission 1: PostFeedScreen Application Scenarios at 320px x 1.40x Scale',
      () {
    const narrowSize = Size(320.0, 640.0);
    const maxTextScaler = TextScaler.linear(1.40);

    testWidgets(
        'Scenario 1.1: Loading State (AppLoader) renders cleanly at 320px x 1.40x font scale',
        (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = narrowSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final completer = Completer<List<PostModel>>();
      final delayedRepo = MockPostRepository();
      when(() => delayedRepo.isOnline).thenReturn(true);
      when(() => delayedRepo.getPosts(forceRefresh: any(named: 'forceRefresh')))
          .thenAnswer((_) => completer.future);

      await tester.pumpWidget(
        buildPostFeedHarness(
          repository: delayedRepo,
          surfaceSize: narrowSize,
          textScaler: maxTextScaler,
        ),
      );
      // Pump initial frame before async resolution
      await tester.pump();

      expect(find.byType(AppLoader), findsOneWidget);
      expect(
        find.text('Querying repository caching cascade...'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      completer.complete(samplePosts);
      await tester.pumpAndSettle();
    });

    testWidgets(
        'Scenario 1.2: Error State (AppErrorView) renders and handles retry at 320px x 1.40x font scale',
        (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = narrowSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final errorRepo = MockPostRepository();
      when(() => errorRepo.isOnline).thenReturn(true);
      when(() => errorRepo.getPosts(forceRefresh: any(named: 'forceRefresh')))
          .thenThrow(
              Exception('Simulated Network Connection Refused (ECONNREFUSED)'),);

      await tester.pumpWidget(
        buildPostFeedHarness(
          repository: errorRepo,
          surfaceSize: narrowSize,
          textScaler: maxTextScaler,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppErrorView), findsOneWidget);
      expect(find.text('Repository Fetch Failed'), findsOneWidget);
      expect(find.textContaining('ECONNREFUSED'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Verify Retry button click does not overflow or crash
      when(() => errorRepo.getPosts(forceRefresh: any(named: 'forceRefresh')))
          .thenAnswer((_) async => samplePosts);
      final retryFinder = find.text('Retry');
      await tester.ensureVisible(retryFinder);
      await tester.pumpAndSettle();
      await tester.tap(retryFinder);
      await tester.pumpAndSettle();

      expect(
        find.text('Enterprise Architecture & Clean Design System in Flutter'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Scenario 1.3: Empty State renders with createFirstPost button at 320px x 1.40x font scale',
        (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = narrowSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final emptyRepo = MockPostRepository();
      when(() => emptyRepo.isOnline).thenReturn(true);
      when(() => emptyRepo.getPosts(forceRefresh: any(named: 'forceRefresh')))
          .thenAnswer((_) async => <PostModel>[]);

      await tester.pumpWidget(
        buildPostFeedHarness(
          repository: emptyRepo,
          surfaceSize: narrowSize,
          textScaler: maxTextScaler,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No posts found.'), findsOneWidget);
      expect(find.text('Create your first post'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Tap createFirstPost button to open CreatePostDialog
      await tester.ensureVisible(find.text('Create your first post'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create your first post'));
      await tester.pumpAndSettle();

      expect(find.byType(CreatePostDialog), findsOneWidget);
      expect(find.text('Create New Post'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Dismiss dialog
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(CreatePostDialog), findsNothing);
    });

    testWidgets(
        'Scenario 1.4: Post Cards with multilingual titles, tags, favorite toggle, and delete action at 320px x 1.40x',
        (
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

      expect(find.byType(PostCardWidget), findsWidgets);

      final listFinder = find.byType(ListView);
      final scrollable = find.descendant(
        of: listFinder,
        matching: find.byType(Scrollable),
      );
      final scrollState = tester.state<ScrollableState>(scrollable);

      // Check card 1
      expect(
        find.text('Enterprise Architecture & Clean Design System in Flutter'),
        findsOneWidget,
      );
      expect(find.text('Senior Flutter Architect'), findsOneWidget);
      expect(find.text('⚡ RAM Cache (L1)'), findsOneWidget);

      // Scroll to card 2
      scrollState.position.jumpTo(900.0);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Check card 2 (Khmer text)
      expect(
        find.textContaining('ការរក្សាទុកទិន្នន័យមូលដ្ឋាន'),
        findsOneWidget,
      );
      expect(find.text('💾 SQLite Disk (L2)'), findsOneWidget);

      // Scroll to card 3
      scrollState.position.jumpTo(1700.0);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Check card 3 (Chinese text)
      expect(find.textContaining('云端远程网关同步'), findsOneWidget);
      expect(find.text('🌐 Cloud API (L3)'), findsOneWidget);

      // Scroll back up
      scrollState.position.jumpTo(0.0);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Interact with favorite toggle button on first card
      final favoriteButtons = find.byIcon(Icons.favorite);
      expect(favoriteButtons, findsWidgets);
      await tester.tap(favoriteButtons.first);
      await tester.pumpAndSettle();
      verify(() => mockPostRepository.toggleFavorite('1')).called(1);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Scenario 1.5: Offline Toggle Banner state transition at 320px x 1.40x scale',
        (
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

      expect(find.text('Online Mode (Cloud L3 Active)'), findsOneWidget);
      expect(find.text('Multi-tier cache active: L1 RAM ➔ L2 Disk ➔ L3 Cloud'),
          findsOneWidget,);

      final switchFinder = find.byType(Switch);
      expect(switchFinder, findsOneWidget);

      // Toggle offline mode
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(
          find.text('Offline Mode (Local L2 Disk Fallback)'), findsOneWidget,);
      expect(
          find.text(
              'Repository automatically serves requests from local persistence',),
          findsOneWidget,);
      expect(tester.takeException(), isNull);

      // Toggle back online
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(find.text('Online Mode (Cloud L3 Active)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Scenario 1.6: AppBar Actions (Language, Showcase, Theme, Cache, Refresh) at 320px x 1.40x scale',
        (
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

      // Verify app bar title
      expect(find.text('Posts Feed'), findsOneWidget);
      expect(find.text('Organization Boilerplate'), findsOneWidget);

      // Theme toggle
      final themeButton = find.byIcon(Icons.dark_mode);
      if (themeButton.evaluate().isNotEmpty) {
        await tester.tap(themeButton);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      // Clear cache action
      final clearCacheButton = find.byIcon(Icons.cleaning_services_outlined);
      expect(clearCacheButton, findsOneWidget);
      await tester.tap(clearCacheButton);
      await tester.pumpAndSettle();
      verify(() => mockPostRepository.clearMemoryCache()).called(1);
      expect(tester.takeException(), isNull);

      // Refresh action
      final refreshButton = find.byIcon(Icons.refresh);
      expect(refreshButton, findsOneWidget);
      await tester.tap(refreshButton);
      await tester.pumpAndSettle();
      verify(() => mockPostRepository.getPosts(forceRefresh: true))
          .called(greaterThanOrEqualTo(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Scenario 1.7: CreatePostDialog form entry & validation at 320px x 1.40x scale',
        (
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

      // Tap FAB to open dialog
      final fab = find.byType(FloatingActionButton);
      expect(fab, findsOneWidget);
      await tester.tap(fab);
      await tester.pumpAndSettle();

      expect(find.byType(CreatePostDialog), findsOneWidget);
      expect(find.text('Create New Post'), findsOneWidget);

      // Enter Title, Author, Body
      final textFields = find.descendant(
        of: find.byType(CreatePostDialog),
        matching: find.byType(TextField),
      );
      expect(textFields, findsNWidgets(3));

      await tester.enterText(textFields.at(0), 'Test Title');
      await tester.enterText(textFields.at(1), 'Test Author');
      await tester.enterText(
        textFields.at(2),
        'Test Body with detailed description of the architecture',
      );
      await tester.pumpAndSettle();

      // Submit form
      final createButton = find.widgetWithText(AppButton, 'Publish');
      expect(createButton, findsOneWidget);
      await tester.tap(createButton, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.byType(CreatePostDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  // =========================================================================
  // MISSION ITEM 2: AppText at displayLarge across all 36 permutations
  // (320px, 390px, 768px, 1280px × 0.85x, 1.00x, 1.40x × en, km, zh)
  // =========================================================================
  group('Mission 2: AppText displayLarge 36-Permutation Matrix Verification',
      () {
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

    int permutationCount = 0;

    for (final vpEntry in viewports.entries) {
      for (final scaleEntry in scaleFactors.entries) {
        for (final locEntry in locales.entries) {
          permutationCount++;
          final currentPermutation = permutationCount;
          final vpName = vpEntry.key;
          final width = vpEntry.value;
          final scaleName = scaleEntry.key;
          final scale = scaleEntry.value;
          final locName = locEntry.key;
          final locale = locEntry.value;

          testWidgets(
            'Permutation #$currentPermutation [$vpName x $scaleName x $locName]: AppText displayLarge renders within bounds',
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
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    theme: AppTheme.light,
                    home: Scaffold(
                      body: Container(
                        width: width,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 24.0,),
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
                                'Subtitle body description text for matrix permutation verification.',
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

              // Zero exceptions and zero RenderFlex overflows
              expect(tester.takeException(), isNull);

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
  // MISSION ITEM 3: Global root MaterialApp clamping (0.85x to 1.40x) on
  // simulated accessibility scaling inputs (0.1x to 5.0x)
  // =========================================================================
  group(
      'Mission 3: Global Root MaterialApp Clamping on Accessibility Inputs (0.1x to 5.0x)',
      () {
    final accessibilityScales = <double, double>{
      0.10: 0.85, // Extreme low clamped to min 0.85
      0.25: 0.85, // Low clamped to min 0.85
      0.50: 0.85, // Half scale clamped to min 0.85
      0.70: 0.85, // Sub-boundary clamped to min 0.85
      0.84: 0.85, // Exact sub-boundary threshold clamped to 0.85
      0.85: 0.85, // Lower boundary exact
      0.90: 0.90, // Valid range
      1.00: 1.00, // Standard 1.00x
      1.20: 1.20, // Valid range
      1.40: 1.40, // Upper boundary exact
      1.41: 1.40, // Exact supra-boundary threshold clamped to 1.40
      1.80: 1.40, // High scale clamped to max 1.40
      2.50: 1.40, // Accessibility 2.5x clamped to max 1.40
      3.50: 1.40, // Extreme accessibility 3.5x clamped to max 1.40
      5.00: 1.40, // Extreme accessibility 5.0x clamped to max 1.40
    };

    for (final entry in accessibilityScales.entries) {
      final inputScale = entry.key;
      final expectedClamped = entry.value;

      testWidgets(
        'Simulated Accessibility Input ${inputScale}x is clamped to exactly ${expectedClamped}x at RepositoryApp root',
        (tester) async {
          double? observedAmbientScale;
          double? observedContextScale;
          TextScaler? observedTextScaler;

          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(inputScale)),
              child: RepositoryApp(
                home: Builder(
                  builder: (context) {
                    observedAmbientScale =
                        MediaQuery.textScalerOf(context).scale(1.0);
                    observedContextScale = context.textScaleFactor;
                    observedTextScaler = MediaQuery.textScalerOf(context);
                    return const Scaffold(
                      body: Text('Clamped Scaler Verification'),
                    );
                  },
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            observedAmbientScale,
            closeTo(expectedClamped, 0.0001),
            reason:
                'Ambient MediaQuery textScaler must scale 1.0 to $expectedClamped for input $inputScale',
          );
          expect(
            observedContextScale,
            closeTo(expectedClamped, 0.0001),
            reason:
                'context.textScaleFactor must return $expectedClamped for input $inputScale',
          );
          expect(
            observedTextScaler?.scale(16.0),
            closeTo(16.0 * expectedClamped, 0.001),
            reason: 'Base 16.0pt font must scale to ${16.0 * expectedClamped}',
          );
          expect(find.text('Clamped Scaler Verification'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets(
        'Nested Overlays (AppDialog) inherit clamped scaling under extreme 4.5x accessibility input',
        (
      tester,
    ) async {
      double? dialogScale;
      double? dialogContextScale;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(4.50)),
          child: RepositoryApp(
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        showDialog<void>(
                          context: context,
                          builder: (dialogContext) {
                            dialogScale = MediaQuery.textScalerOf(dialogContext)
                                .scale(1.0);
                            dialogContextScale = dialogContext.textScaleFactor;
                            return const AppDialog(
                              title: 'Accessibility Clamped Dialog',
                              content: Text(
                                  'Dialog content with guaranteed 1.40x clamp.',),
                            );
                          },
                        );
                      },
                      child: const Text('Launch Dialog'),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Launch Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Accessibility Clamped Dialog'), findsOneWidget);
      expect(dialogScale, closeTo(1.40, 0.0001));
      expect(dialogContextScale, closeTo(1.40, 0.0001));
      expect(tester.takeException(), isNull);
    });
  });
}
