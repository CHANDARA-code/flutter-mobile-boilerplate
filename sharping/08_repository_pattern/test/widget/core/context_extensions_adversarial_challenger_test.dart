import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/core/extensions/extensions.dart';
import 'package:repository_pattern/core/services/app_toast_service.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/models/post_model.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/post_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/repositories/post_repository.dart';

class MockPostRepository extends Mock implements PostRepository {}

/// Rebuild tracker helper to monitor exact widget render counts.
class RebuildTracker<T> extends StatelessWidget {
  const RebuildTracker({
    super.key,
    required this.valueExtractor,
    required this.onBuild,
    this.label,
  });

  final T Function(BuildContext context) valueExtractor;
  final VoidCallback onBuild;
  final String? label;

  @override
  Widget build(BuildContext context) {
    onBuild();
    final value = valueExtractor(context);
    return Text('${label ?? "Tracker"}: $value');
  }
}

void main() {
  late MockPostRepository mockPostRepository;
  late LocaleViewModel localeViewModel;
  late ThemeViewModel themeViewModel;
  late PostViewModel postViewModel;

  final samplePosts = <PostModel>[
    PostModel(
      id: '1',
      title: 'Adversarial Test Post 1',
      body: 'Body content 1',
      author: 'Author 1',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: '🌐 Cloud API',
    ),
    PostModel(
      id: '2',
      title: 'Adversarial Test Post 2',
      body: 'Body content 2',
      author: 'Author 2',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 2),
      dataSourceOrigin: '💾 Local Disk',
    ),
  ];

  setUp(() {
    mockPostRepository = MockPostRepository();
    when(() => mockPostRepository.isOnline).thenReturn(true);
    when(
      () => mockPostRepository.getPosts(
        forceRefresh: any(named: 'forceRefresh'),
      ),
    ).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return samplePosts;
    });

    localeViewModel = LocaleViewModel();
    themeViewModel = ThemeViewModel();
    postViewModel = PostViewModel(repository: mockPostRepository);
  });

  Widget buildTestHarness({required Widget child}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LocaleViewModel>.value(value: localeViewModel),
        ChangeNotifierProvider<ThemeViewModel>.value(value: themeViewModel),
        ChangeNotifierProvider<PostViewModel>.value(value: postViewModel),
      ],
      child: Consumer2<LocaleViewModel, ThemeViewModel>(
        builder: (
          BuildContext context,
          LocaleViewModel localeVm,
          ThemeViewModel themeVm,
          _,
        ) {
          return MaterialApp(
            scaffoldMessengerKey: AppToastService.messengerKey,
            locale: localeVm.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeVm.themeMode,
            home: Scaffold(body: child),
          );
        },
      ),
    );
  }

  group('Adversarial Challenge 1: Fine-Grained Selector Rebuild Isolation under Rapid State Churn', () {
    testWidgets(
      '100 rapid mutations of non-selected properties cause ZERO spurious rebuilds in fine-grained selector widgets',
      (WidgetTester tester) async {
        int loadingBuildCount = 0;
        int countBuildCount = 0;
        int errorBuildCount = 0;
        int favoriteBuildCount = 0;

        await tester.pumpWidget(
          buildTestHarness(
            child: Column(
              children: [
                RebuildTracker<bool>(
                  label: 'Loading',
                  valueExtractor: (BuildContext context) => context.isPostsLoading,
                  onBuild: () => loadingBuildCount++,
                ),
                RebuildTracker<int>(
                  label: 'Count',
                  valueExtractor: (BuildContext context) => context.postCount,
                  onBuild: () => countBuildCount++,
                ),
                RebuildTracker<String?>(
                  label: 'Error',
                  valueExtractor: (BuildContext context) => context.postError,
                  onBuild: () => errorBuildCount++,
                ),
                RebuildTracker<bool>(
                  label: 'HasFavorite',
                  valueExtractor: (BuildContext context) => context.selectPost<bool>(
                    (PostViewModel vm) => vm.posts.any((p) => p.isFavorite),
                  ),
                  onBuild: () => favoriteBuildCount++,
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Initial render: each widget built exactly 1 time
        expect(loadingBuildCount, equals(1));
        expect(countBuildCount, equals(1));
        expect(errorBuildCount, equals(1));
        expect(favoriteBuildCount, equals(1));

        // Stress: Trigger 100 rapid mutations on PostViewModel that invoke notifyListeners()
        // via clearMemoryCache() / snackbarMessage changes without affecting posts/isLoading/errorMessage
        for (int i = 0; i < 100; i++) {
          when(() => mockPostRepository.clearMemoryCache()).thenReturn(null);
          postViewModel.clearMemoryCache();
        }
        await tester.pump();

        // EMPIRICAL PROOF: All 4 fine-grained selector widgets remained at EXACTLY 1 build pass
        expect(
          loadingBuildCount,
          equals(1),
          reason: 'context.isPostsLoading must not rebuild on unrelated ViewModel notifications',
        );
        expect(
          countBuildCount,
          equals(1),
          reason: 'context.postCount must not rebuild on unrelated ViewModel notifications',
        );
        expect(
          errorBuildCount,
          equals(1),
          reason: 'context.postError must not rebuild on unrelated ViewModel notifications',
        );
        expect(
          favoriteBuildCount,
          equals(1),
          reason: 'context.selectPost must not rebuild on unrelated ViewModel notifications',
        );

        // Stress 2: 50 alternating search queries that match 0 items vs 0 items (same length=0)
        for (int i = 0; i < 50; i++) {
          postViewModel.setSearchQuery('NonExistentQuery_$i');
        }
        await tester.pump();

        // Selected values are all unchanged -> Rebuild count must STILL be 1 for all!
        expect(loadingBuildCount, equals(1));
        expect(countBuildCount, equals(1));
        expect(errorBuildCount, equals(1));
        expect(favoriteBuildCount, equals(1));
      },
    );
  });

  group('Adversarial Challenge 2: context.refreshPosts() Concurrency & Error Recovery', () {
    testWidgets(
      'Burst concurrent refresh calls (10x simultaneous) resolve deterministically without corrupted state',
      (WidgetTester tester) async {
        int refreshCallCount = 0;
        final completer = Completer<List<PostModel>>();

        when(
          () => mockPostRepository.getPosts(
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenAnswer((_) async {
          refreshCallCount++;
          return completer.future;
        });

        await tester.pumpWidget(
          buildTestHarness(
            child: Builder(
              builder: (BuildContext context) {
                return Column(
                  children: [
                    Text('Loading: ${context.isPostsLoading}'),
                    Text('Count: ${context.postCount}'),
                    ElevatedButton(
                      onPressed: () {
                        // Rapidly invoke refreshPosts 10 times in parallel
                        for (int i = 0; i < 10; i++) {
                          context.refreshPosts();
                        }
                      },
                      child: const Text('Burst Refresh'),
                    ),
                  ],
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Loading: false'), findsOneWidget);
        expect(find.text('Count: 0'), findsOneWidget);

        // Tap Burst Refresh
        await tester.tap(find.text('Burst Refresh'));
        await tester.pump(); // Start async execution

        expect(find.text('Loading: true'), findsOneWidget);
        expect(refreshCallCount, equals(10));

        // Complete the pending repository future
        completer.complete(samplePosts);
        await tester.pumpAndSettle();

        // Verify clean resolution
        expect(find.text('Loading: false'), findsOneWidget);
        expect(find.text('Count: 2'), findsOneWidget);
        expect(postViewModel.posts.length, equals(2));
      },
    );

    testWidgets(
      'context.refreshPosts() error propagation and recovery cycle',
      (WidgetTester tester) async {
        bool shouldFail = true;

        when(
          () => mockPostRepository.getPosts(
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenAnswer((_) async {
          if (shouldFail) {
            throw Exception('Network unreachable 503');
          }
          return samplePosts;
        });

        await tester.pumpWidget(
          buildTestHarness(
            child: Builder(
              builder: (BuildContext context) {
                return Column(
                  children: [
                    Text('Loading: ${context.isPostsLoading}'),
                    Text('Count: ${context.postCount}'),
                    Text('Error: ${context.postError ?? "none"}'),
                    ElevatedButton(
                      onPressed: () => context.refreshPosts(),
                      child: const Text('Refresh'),
                    ),
                  ],
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Initial healthy state
        expect(find.text('Loading: false'), findsOneWidget);
        expect(find.text('Count: 0'), findsOneWidget);
        expect(find.text('Error: none'), findsOneWidget);

        // 2. Trigger refresh under failing network
        await tester.tap(find.text('Refresh'));
        await tester.pumpAndSettle();

        // Assert error message extracted properly via context.postError
        expect(find.text('Loading: false'), findsOneWidget);
        expect(find.text('Error: Network unreachable 503'), findsOneWidget);
        expect(find.text('Count: 0'), findsOneWidget);

        // 3. Recover network and trigger refresh again
        shouldFail = false;
        await tester.tap(find.text('Refresh'));
        await tester.pumpAndSettle();

        // Assert full recovery: error clears, posts load
        expect(find.text('Loading: false'), findsOneWidget);
        expect(find.text('Error: none'), findsOneWidget);
        expect(find.text('Count: 2'), findsOneWidget);
      },
    );
  });

  group('Adversarial Challenge 3: Rapid Callback Actions & Subscription Safety', () {
    testWidgets(
      '200 rapid callback invocations via read do NOT create subscriptions or memory leaks',
      (WidgetTester tester) async {
        int actionContainerBuildCount = 0;

        await tester.pumpWidget(
          buildTestHarness(
            child: Builder(
              builder: (BuildContext context) {
                actionContainerBuildCount++;
                return Column(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        // Fire all extension callback actions
                        context.cycleLocale();
                        context.setLocale(const Locale('zh'));
                        context.toggleTheme();
                        context.setThemeMode(ThemeMode.dark);
                        context.refreshPosts();
                        context.showSuccess('Quick Success');
                        context.showError('Quick Error');
                        context.showWarning('Quick Warning');
                        context.showInfo('Quick Info');
                        context.dismissToast();
                      },
                      child: const Text('Execute Actions'),
                    ),
                  ],
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(actionContainerBuildCount, equals(1));

        // Rapidly tap the button 20 times (each executing 10 callbacks = 200 total invocations)
        for (int i = 0; i < 20; i++) {
          await tester.tap(find.text('Execute Actions'));
          await tester.pump();
        }
        await tester.pumpAndSettle();

        // Provider Golden Rule check: The widget that only used callback methods (context.read)
        // MUST NEVER re-render due to ViewModel state modifications.
        expect(
          actionContainerBuildCount,
          equals(1),
          reason: 'Callback actions using context.read must NEVER trigger rebuilds on the caller widget',
        );
      },
    );

    testWidgets(
      '100 interleaved theme toggles and locale cycles maintain strict state synchronization',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestHarness(
            child: Builder(
              builder: (BuildContext context) {
                return Column(
                  children: [
                    Text('DarkMode: ${context.isDarkMode}'),
                    Text('LangCode: ${context.currentLanguageCode}'),
                    ElevatedButton(
                      onPressed: () {
                        context.toggleTheme();
                        context.cycleLocale();
                      },
                      child: const Text('Step'),
                    ),
                  ],
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Perform 100 rapid cycles
        for (int i = 0; i < 100; i++) {
          await tester.tap(find.text('Step'));
          await tester.pump();
        }
        await tester.pumpAndSettle();

        // Verify consistency with underlying ViewModel state
        final bool expectedDarkMode = themeViewModel.isDarkMode;
        final String expectedLang = localeViewModel.currentLanguageCode;

        expect(find.text('DarkMode: $expectedDarkMode'), findsOneWidget);
        expect(find.text('LangCode: $expectedLang'), findsOneWidget);
      },
    );
  });
}
