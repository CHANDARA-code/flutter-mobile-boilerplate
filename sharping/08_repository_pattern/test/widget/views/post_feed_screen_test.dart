import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/models/post_model.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/post_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/presentation/views/post_feed_screen.dart';
import 'package:repository_pattern/repositories/post_repository.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late MockPostRepository mockRepository;
  late LocaleViewModel localeViewModel;

  final samplePosts = [
    PostModel(
      id: '1',
      title: 'Architecting Flutter',
      body: 'Clean code and repository patterns.',
      author: 'Tech Lead',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: '🌐 Cloud API',
    ),
  ];

  setUp(() {
    mockRepository = MockPostRepository();
    localeViewModel = LocaleViewModel();
    when(() => mockRepository.isOnline).thenReturn(true);
    when(() => mockRepository.getPosts(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => samplePosts);
  });

  Widget createTestWidget({LocaleViewModel? localeVm}) {
    final lVm = localeVm ?? localeViewModel;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeViewModel>(create: (_) => ThemeViewModel()),
        ChangeNotifierProvider<LocaleViewModel>.value(value: lVm),
        ChangeNotifierProvider<PostViewModel>(
          create: (_) => PostViewModel(repository: mockRepository),
        ),
      ],
      child: Consumer<LocaleViewModel>(
        builder: (context, currentLocaleVm, _) {
          return MaterialApp(
            locale: currentLocaleVm.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            home: const PostFeedScreen(),
          );
        },
      ),
    );
  }

  group('PostFeedScreen Widget Tests', () {
    testWidgets('renders feed screen and displays loaded posts with localized title', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Posts Feed'), findsOneWidget);
      expect(find.text('Architecting Flutter'), findsOneWidget);
      expect(find.text('Clean code and repository patterns.'), findsOneWidget);
      expect(find.text('Tech Lead'), findsOneWidget);
    });

    testWidgets('filters posts when search text is entered', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final searchField = find.byType(TextField);
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, 'NonMatchingQuery');
      await tester.pumpAndSettle();

      expect(find.text('Architecting Flutter'), findsNothing);
      expect(find.text('No posts found.'), findsOneWidget);
    });

    testWidgets('shows offline banner when offline mode is toggled', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Online Mode (Cloud L3 Active)'), findsOneWidget);

      final switchFinder = find.byType(Switch);
      expect(switchFinder, findsOneWidget);

      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(find.text('Offline Mode (Local L2 Disk Fallback)'), findsOneWidget);
    });

    testWidgets('switches locale dynamically using 3-way language switcher (EN -> KM -> ZH -> EN)', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Initial English state
      expect(find.text('Posts Feed'), findsOneWidget);
      expect(find.text('New Post'), findsOneWidget);

      // 1. Open Language Switcher Menu
      final switcherBtn = find.byKey(const Key('btn_language_switcher'));
      expect(switcherBtn, findsOneWidget);
      await tester.tap(switcherBtn);
      await tester.pumpAndSettle();

      // Verify all 3 menu options exist
      expect(find.byKey(const Key('menu_locale_en')), findsOneWidget);
      expect(find.byKey(const Key('menu_locale_km')), findsOneWidget);
      expect(find.byKey(const Key('menu_locale_zh')), findsOneWidget);

      // 2. Select Khmer
      await tester.tap(find.byKey(const Key('menu_locale_km')));
      await tester.pumpAndSettle();

      expect(find.text('ផ្ទាំងព័ត៌មានអត្ថបទ'), findsOneWidget);
      expect(find.text('អត្ថបទថ្មី'), findsOneWidget);
      expect(find.text('Posts Feed'), findsNothing);

      // 3. Switch to Chinese
      await tester.tap(find.byKey(const Key('btn_language_switcher')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('menu_locale_zh')));
      await tester.pumpAndSettle();

      expect(find.text('文章列表'), findsOneWidget);
      expect(find.text('新建文章'), findsOneWidget);
      expect(find.text('ផ្ទាំងព័ត៌មានអត្ថបទ'), findsNothing);

      // 4. Switch back to English
      await tester.tap(find.byKey(const Key('btn_language_switcher')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('menu_locale_en')));
      await tester.pumpAndSettle();

      expect(find.text('Posts Feed'), findsOneWidget);
      expect(find.text('New Post'), findsOneWidget);
    });
  });
}
