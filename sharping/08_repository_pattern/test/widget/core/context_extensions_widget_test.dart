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

/// Rebuild tracker harness component that counts every build pass.
class RebuildTrackerWidget<T> extends StatelessWidget {
  const RebuildTrackerWidget({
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
      title: 'Alpha Post',
      body: 'Alpha Body',
      author: 'Author A',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: '🌐 Cloud API',
    ),
    PostModel(
      id: '2',
      title: 'Beta Post',
      body: 'Beta Body',
      author: 'Author B',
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
      await Future<void>.delayed(const Duration(milliseconds: 50));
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

  group('Tier 1: Localization Context Extensions Widget Tests', () {
    testWidgets(
      'context.l10n, context.locale, context.currentLanguageCode reflect active locale dynamically',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestHarness(
            child: Builder(
              builder: (BuildContext context) {
                return Column(
                  children: [
                    Text('Title: ${context.l10n.postsFeedTitle}'),
                    Text('Locale: ${context.locale.languageCode}'),
                    Text('Code: ${context.currentLanguageCode}'),
                    ElevatedButton(
                      onPressed: () => context.cycleLocale(),
                      child: const Text('Cycle Button'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.setLocale(const Locale('zh')),
                      child: const Text('Set Chinese Button'),
                    ),
                  ],
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Initial English
        expect(find.text('Title: Posts Feed'), findsOneWidget);
        expect(find.text('Locale: en'), findsOneWidget);
        expect(find.text('Code: en'), findsOneWidget);

        // 2. Tap cycle button -> KM (Khmer)
        await tester.tap(find.text('Cycle Button'));
        await tester.pumpAndSettle();

        expect(find.text('Title: ផ្ទាំងព័ត៌មានអត្ថបទ'), findsOneWidget);
        expect(find.text('Locale: km'), findsOneWidget);
        expect(find.text('Code: km'), findsOneWidget);

        // 3. Tap cycle button -> ZH (Chinese)
        await tester.tap(find.text('Cycle Button'));
        await tester.pumpAndSettle();

        expect(find.text('Title: 文章列表'), findsOneWidget);
        expect(find.text('Locale: zh'), findsOneWidget);
        expect(find.text('Code: zh'), findsOneWidget);

        // 4. Tap cycle button -> back to EN (English)
        await tester.tap(find.text('Cycle Button'));
        await tester.pumpAndSettle();

        expect(find.text('Title: Posts Feed'), findsOneWidget);
        expect(find.text('Locale: en'), findsOneWidget);
        expect(find.text('Code: en'), findsOneWidget);

        // 5. Use setLocale explicit button to ZH
        await tester.tap(find.text('Set Chinese Button'));
        await tester.pumpAndSettle();

        expect(find.text('Title: 文章列表'), findsOneWidget);
        expect(find.text('Locale: zh'), findsOneWidget);
        expect(find.text('Code: zh'), findsOneWidget);
      },
    );
  });

  group('Tier 2: Theme & Design System Context Extensions Widget Tests', () {
    testWidgets(
      'context.appTheme, context.isDarkMode, toggleTheme, and setThemeMode function reactively',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestHarness(
            child: Builder(
              builder: (BuildContext context) {
                final themeTokens = context.appTheme;
                return Column(
                  children: [
                    Text('DarkMode: ${context.isDarkMode}'),
                    Container(
                      key: const Key('card_bg_box'),
                      color: themeTokens.cardBackground,
                    ),
                    Container(
                      key: const Key('primary_box'),
                      color: themeTokens.primary,
                    ),
                    ElevatedButton(
                      onPressed: () => context.toggleTheme(),
                      child: const Text('Toggle Theme'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.setThemeMode(ThemeMode.dark),
                      child: const Text('Set Dark'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.setThemeMode(ThemeMode.light),
                      child: const Text('Set Light'),
                    ),
                  ],
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('DarkMode: false'), findsOneWidget);
        final lightExtension = AppThemeExtension.light();
        final darkExtension = AppThemeExtension.dark();

        final lightBox = tester.widget<Container>(find.byKey(const Key('card_bg_box')));
        expect(lightBox.color, equals(lightExtension.cardBackground));

        // Toggle Theme -> dark
        await tester.tap(find.text('Toggle Theme'));
        await tester.pumpAndSettle();

        expect(find.text('DarkMode: true'), findsOneWidget);
        final darkBox = tester.widget<Container>(find.byKey(const Key('card_bg_box')));
        expect(darkBox.color, equals(darkExtension.cardBackground));

        // Set Light explicitly
        await tester.tap(find.text('Set Light'));
        await tester.pumpAndSettle();

        expect(find.text('DarkMode: false'), findsOneWidget);

        // Set Dark explicitly
        await tester.tap(find.text('Set Dark'));
        await tester.pumpAndSettle();

        expect(find.text('DarkMode: true'), findsOneWidget);
      },
    );
  });

  group('Tier 3: Toast & Feedback Context Extensions Widget Tests', () {
    testWidgets(
      'context.showSuccess, showError, showWarning, showInfo and dismissToast trigger toasts',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestHarness(
            child: Builder(
              builder: (BuildContext context) {
                return Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => context.showSuccess('Operation Success'),
                      child: const Text('Show Success'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.showError('Operation Failed'),
                      child: const Text('Show Error'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.showWarning('Operation Warning'),
                      child: const Text('Show Warning'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.showInfo('Operation Info'),
                      child: const Text('Show Info'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.dismissToast(),
                      child: const Text('Dismiss Toast'),
                    ),
                  ],
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Show Success
        await tester.tap(find.text('Show Success'));
        await tester.pump();
        expect(find.text('Operation Success'), findsOneWidget);

        // Show Error replaces current toast
        await tester.tap(find.text('Show Error'));
        await tester.pump();
        expect(find.text('Operation Failed'), findsOneWidget);

        // Show Warning replaces current toast
        await tester.tap(find.text('Show Warning'));
        await tester.pump();
        expect(find.text('Operation Warning'), findsOneWidget);

        // Show Info replaces current toast
        await tester.tap(find.text('Show Info'));
        await tester.pump();
        expect(find.text('Operation Info'), findsOneWidget);

        // Dismiss Toast removes toast from tree
        await tester.tap(find.text('Dismiss Toast'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Operation Info'), findsNothing);
      },
    );
  });

  group('Tier 4: Fine-Grained Selectors & Rebuild Isolation Widget Tests', () {
    testWidgets(
      'Fine-grained selectors isolate widget rebuilds empirically across multi-step mutations',
      (WidgetTester tester) async {
        int loadingBuildCount = 0;
        int countBuildCount = 0;
        int errorBuildCount = 0;
        int hasFavoriteBuildCount = 0;

        await tester.pumpWidget(
          buildTestHarness(
            child: Column(
              children: [
                RebuildTrackerWidget<bool>(
                  label: 'Loading',
                  valueExtractor: (BuildContext context) => context.isPostsLoading,
                  onBuild: () => loadingBuildCount++,
                ),
                RebuildTrackerWidget<int>(
                  label: 'Count',
                  valueExtractor: (BuildContext context) => context.postCount,
                  onBuild: () => countBuildCount++,
                ),
                RebuildTrackerWidget<String?>(
                  label: 'Error',
                  valueExtractor: (BuildContext context) => context.postError,
                  onBuild: () => errorBuildCount++,
                ),
                RebuildTrackerWidget<bool>(
                  label: 'HasFavorite',
                  valueExtractor: (BuildContext context) => context.selectPost<bool>(
                    (PostViewModel vm) => vm.posts.any((p) => p.isFavorite),
                  ),
                  onBuild: () => hasFavoriteBuildCount++,
                ),
                Builder(
                  builder: (BuildContext context) {
                    return ElevatedButton(
                      onPressed: () => context.refreshPosts(),
                      child: const Text('Refresh Posts'),
                    );
                  },
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Initial State assertions
        expect(find.text('Loading: false'), findsOneWidget);
        expect(find.text('Count: 0'), findsOneWidget);
        expect(find.text('Error: null'), findsOneWidget);
        expect(find.text('HasFavorite: false'), findsOneWidget);

        expect(loadingBuildCount, equals(1));
        expect(countBuildCount, equals(1));
        expect(errorBuildCount, equals(1));
        expect(hasFavoriteBuildCount, equals(1));

        // 2. Action: Start fetch (isLoading becomes true)
        await tester.tap(find.text('Refresh Posts'));
        await tester.pump(); // Advance to loading state

        expect(find.text('Loading: true'), findsOneWidget);
        // ONLY Loading widget rebuilds!
        expect(loadingBuildCount, equals(2));
        expect(countBuildCount, equals(1));
        expect(errorBuildCount, equals(1));
        expect(hasFavoriteBuildCount, equals(1));

        // 3. Action: Complete fetch (isLoading becomes false, 2 posts loaded with 1 favorite)
        await tester.pumpAndSettle();

        expect(find.text('Loading: false'), findsOneWidget);
        expect(find.text('Count: 2'), findsOneWidget);
        expect(find.text('Error: null'), findsOneWidget);
        expect(find.text('HasFavorite: true'), findsOneWidget);

        // Loading rebuilt (2 -> 3), Count rebuilt (1 -> 2), HasFavorite rebuilt (1 -> 2), Error did NOT rebuild (still 1)
        expect(loadingBuildCount, equals(3));
        expect(countBuildCount, equals(2));
        expect(errorBuildCount, equals(1));
        expect(hasFavoriteBuildCount, equals(2));

        // 4. Action: Mutate search query with filter matching 1 post ('Alpha')
        // postCount changes 2 -> 1, but isLoading remains false, Error remains null, HasFavorite remains true
        postViewModel.setSearchQuery('Alpha');
        await tester.pumpAndSettle();

        expect(find.text('Count: 1'), findsOneWidget);
        expect(countBuildCount, equals(3));
        // Unrelated widgets must NOT rebuild!
        expect(loadingBuildCount, equals(3));
        expect(errorBuildCount, equals(1));
        // HasFavorite: 'Alpha' has isFavorite=false -> HasFavorite changes true -> false
        expect(hasFavoriteBuildCount, equals(3));
        expect(find.text('HasFavorite: false'), findsOneWidget);

        // 5. Action: Mutate search query with same result count ('Alph') -> count remains 1, HasFavorite remains false
        postViewModel.setSearchQuery('Alph');
        await tester.pumpAndSettle();

        // Zero rebuilds because selected values did not change!
        expect(countBuildCount, equals(3));
        expect(loadingBuildCount, equals(3));
        expect(errorBuildCount, equals(1));
        expect(hasFavoriteBuildCount, equals(3));
      },
    );
  });

  group('Provider Golden Rule Verification Widget Tests', () {
    testWidgets(
      'Action callback extensions (read) do not create subscriptions or cause widget rebuilds on ViewModel mutation',
      (WidgetTester tester) async {
        int actionButtonBuildCount = 0;

        await tester.pumpWidget(
          buildTestHarness(
            child: Column(
              children: [
                Builder(
                  builder: (BuildContext context) {
                    actionButtonBuildCount++;
                    return ElevatedButton(
                      onPressed: () {
                        context.cycleLocale();
                        context.toggleTheme();
                        context.refreshPosts();
                      },
                      child: const Text('Trigger Actions'),
                    );
                  },
                ),
                Builder(
                  builder: (BuildContext context) {
                    return Text('Watched Dark: ${context.isDarkMode}');
                  },
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(actionButtonBuildCount, equals(1));
        expect(find.text('Watched Dark: false'), findsOneWidget);

        // Mutate ThemeViewModel directly
        themeViewModel.toggleTheme();
        await tester.pumpAndSettle();

        expect(find.text('Watched Dark: true'), findsOneWidget);
        // The action button widget ONLY used `read` inside callbacks/methods and MUST NOT rebuild!
        expect(actionButtonBuildCount, equals(1));

        // Mutate LocaleViewModel directly
        localeViewModel.cycleLocale();
        await tester.pumpAndSettle();

        expect(actionButtonBuildCount, equals(1));

        // Mutate PostViewModel directly
        postViewModel.setSearchQuery('Test Query');
        await tester.pumpAndSettle();

        expect(actionButtonBuildCount, equals(1));
      },
    );
  });

  group('Stress & Rapid Sequential Interactions Widget Tests', () {
    testWidgets(
      'Handles rapid sequential theme toggles and locale switches without exceptions',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestHarness(
            child: Builder(
              builder: (BuildContext context) {
                return Column(
                  children: [
                    Text('Mode: ${context.isDarkMode}'),
                    Text('Code: ${context.currentLanguageCode}'),
                    ElevatedButton(
                      onPressed: () => context.toggleTheme(),
                      child: const Text('Toggle'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.cycleLocale(),
                      child: const Text('Cycle'),
                    ),
                  ],
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        for (int i = 0; i < 30; i++) {
          await tester.tap(find.text('Toggle'));
          await tester.pump();
          await tester.tap(find.text('Cycle'));
          await tester.pump();
        }
        await tester.pumpAndSettle();

        expect(find.byType(MaterialApp), findsOneWidget);
      },
    );
  });
}
