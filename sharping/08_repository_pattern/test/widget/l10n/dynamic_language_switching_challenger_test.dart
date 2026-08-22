import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/app.dart';
import 'package:repository_pattern/models/post_model.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/post_view_model.dart';
import 'package:repository_pattern/presentation/view_models/showcase_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase_screen.dart';
import 'package:repository_pattern/presentation/views/post_feed_screen.dart';
import 'package:repository_pattern/presentation/views/widgets/create_post_dialog.dart';
import 'package:repository_pattern/repositories/post_repository.dart';

class FakePostRepository implements PostRepository {
  List<PostModel> mockPosts = [
    PostModel(
      id: 'post-101',
      title: 'Empirical Localization Architecture',
      body: 'Validating reactive 3-way language switching across English, Khmer, and Chinese.',
      author: 'Challenger Agent',
      isFavorite: false,
      createdAt: DateTime(2026, 8, 22),
      dataSourceOrigin: '⚡ RAM (L1)',
    ),
  ];

  @override
  bool isOnline = true;

  @override
  Future<List<PostModel>> getPosts({bool forceRefresh = false}) async {
    return List.from(mockPosts);
  }

  @override
  Future<PostModel> createPost(String title, String body, String author) async {
    final post = PostModel(
      id: 'post-${mockPosts.length + 1}',
      title: title,
      body: body,
      author: author,
      isFavorite: false,
      createdAt: DateTime(2026, 8, 22),
      dataSourceOrigin: '⚡ RAM (L1)',
    );
    mockPosts.add(post);
    return post;
  }

  @override
  Future<void> toggleFavorite(String id) async {
    final idx = mockPosts.indexWhere((p) => p.id == id);
    if (idx != -1) {
      final p = mockPosts[idx];
      mockPosts[idx] = p.copyWith(isFavorite: !p.isFavorite);
    }
  }

  @override
  Future<void> deletePost(String id) async {
    mockPosts.removeWhere((p) => p.id == id);
  }

  @override
  void clearMemoryCache() {}
}

void main() {
  group('Empirical Challenge: Dynamic 3-Way Language Switching & Reactivity', () {
    late LocaleViewModel localeVm;
    late ThemeViewModel themeVm;
    late PostViewModel postVm;
    late ShowcaseViewModel showcaseVm;
    late FakePostRepository fakeRepo;

    setUp(() {
      localeVm = LocaleViewModel();
      themeVm = ThemeViewModel();
      showcaseVm = ShowcaseViewModel();
      fakeRepo = FakePostRepository();
      postVm = PostViewModel(repository: fakeRepo);
    });

    Widget createTestEnvironment({Widget? home}) {
      return ChangeNotifierProvider<ShowcaseViewModel>.value(
        value: showcaseVm,
        child: RepositoryApp(
          localeViewModel: localeVm,
          themeViewModel: themeVm,
          postViewModel: postVm,
          home: home,
        ),
      );
    }

    testWidgets('1. Full round-trip dynamic locale switching across EN -> KM -> ZH -> EN in widget tree', (tester) async {
      await tester.pumpWidget(createTestEnvironment(home: const PostFeedScreen()));
      await tester.pumpAndSettle();

      // Step A: English Baseline
      expect(localeVm.locale, equals(const Locale('en')));
      expect(find.text('Posts Feed'), findsOneWidget);
      expect(find.text('New Post'), findsOneWidget);

      // Step B: Switch to Khmer (km)
      localeVm.setLocale(const Locale('km'));
      await tester.pumpAndSettle();

      expect(localeVm.locale, equals(const Locale('km')));
      expect(localeVm.isKhmer, isTrue);
      expect(find.text('ផ្ទាំងព័ត៌មានអត្ថបទ'), findsOneWidget);
      expect(find.text('អត្ថបទថ្មី'), findsOneWidget);
      expect(find.text('Posts Feed'), findsNothing);

      // Step C: Switch to Chinese (zh)
      localeVm.setLocale(const Locale('zh'));
      await tester.pumpAndSettle();

      expect(localeVm.locale, equals(const Locale('zh')));
      expect(localeVm.isChinese, isTrue);
      expect(find.text('文章列表'), findsOneWidget);
      expect(find.text('新建文章'), findsOneWidget);
      expect(find.text('ផ្ទាំងព័ត៌មានអត្ថបទ'), findsNothing);

      // Step D: Return to English (en)
      localeVm.setLocale(const Locale('en'));
      await tester.pumpAndSettle();

      expect(localeVm.locale, equals(const Locale('en')));
      expect(localeVm.isEnglish, isTrue);
      expect(find.text('Posts Feed'), findsOneWidget);
      expect(find.text('New Post'), findsOneWidget);
      expect(find.text('文章列表'), findsNothing);
    });

    testWidgets('2. MaterialApp updates reactively without app reload or destroying child form state', (tester) async {
      await tester.pumpWidget(createTestEnvironment(home: const PostFeedScreen()));
      await tester.pumpAndSettle();

      // Open CreatePostDialog while in English
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.byType(CreatePostDialog), findsOneWidget);
      expect(find.text('Create New Post'), findsOneWidget);
      expect(find.text('Publish'), findsOneWidget);

      // Enter text into input fields
      final titleField = find.widgetWithText(TextField, 'Enter post title');
      expect(titleField, findsOneWidget);
      await tester.enterText(titleField, 'Persistent Input Value');
      await tester.pump();

      // Dynamically switch to Chinese while dialog is still open
      localeVm.setLocale(const Locale('zh'));
      await tester.pumpAndSettle();

      // Verify dialog titles and buttons updated to Chinese
      expect(find.text('创建新文章'), findsOneWidget);
      expect(find.text('发布'), findsOneWidget);
      expect(find.text('取消'), findsOneWidget);

      // Verify user input in title field was PRESERVED across reactive locale update
      expect(find.text('Persistent Input Value'), findsOneWidget);

      // Switch to Khmer while dialog is open
      localeVm.setLocale(const Locale('km'));
      await tester.pumpAndSettle();

      // Verify dialog updated to Khmer
      expect(find.text('បង្កើតអត្ថបទថ្មី'), findsOneWidget);
      expect(find.text('បោះពុម្ពផ្សាយ'), findsOneWidget);
      expect(find.text('Persistent Input Value'), findsOneWidget);

      // Close dialog
      await tester.tap(find.text('បោះបង់'));
      await tester.pumpAndSettle();
      expect(find.byType(CreatePostDialog), findsNothing);
    });

    testWidgets('3. Interactive 3-way switcher widget on Post Feed Screen', (tester) async {
      await tester.pumpWidget(createTestEnvironment(home: const PostFeedScreen()));
      await tester.pumpAndSettle();

      final switcherFinder = find.byKey(const Key('btn_language_switcher'));
      expect(switcherFinder, findsOneWidget);

      // Open popup menu
      await tester.tap(switcherFinder);
      await tester.pumpAndSettle();

      // Check all 3 options rendered with checkmark on English
      expect(find.byKey(const Key('menu_locale_en')), findsOneWidget);
      expect(find.byKey(const Key('menu_locale_km')), findsOneWidget);
      expect(find.byKey(const Key('menu_locale_zh')), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      // Tap Khmer
      await tester.tap(find.byKey(const Key('btn_locale_km')));
      await tester.pumpAndSettle();

      expect(localeVm.currentLanguageCode, equals('km'));
      expect(find.text('ផ្ទាំងព័ត៌មានអត្ថបទ'), findsOneWidget);

      // Re-open and verify checkmark moved to Khmer
      await tester.tap(switcherFinder);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      // Tap Chinese
      await tester.tap(find.byKey(const Key('btn_locale_zh')));
      await tester.pumpAndSettle();

      expect(localeVm.currentLanguageCode, equals('zh'));
      expect(find.text('文章列表'), findsOneWidget);
    });

    testWidgets('4. Interactive 3-way switcher widget on Showcase Screen header', (tester) async {
      await tester.pumpWidget(createTestEnvironment(home: const DesignSystemShowcaseScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Design System Showcase'), findsOneWidget);
      final switcherFinder = find.byKey(const Key('btn_language_switcher'));
      expect(switcherFinder, findsOneWidget);

      // Tap switcher in header and select Chinese
      await tester.tap(switcherFinder);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_locale_zh')));
      await tester.pumpAndSettle();

      expect(localeVm.currentLanguageCode, equals('zh'));
      expect(localeVm.isChinese, isTrue);

      // Tap switcher in header and select English
      await tester.tap(switcherFinder);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_locale_en')));
      await tester.pumpAndSettle();

      expect(localeVm.currentLanguageCode, equals('en'));
      expect(localeVm.isEnglish, isTrue);
    });

    testWidgets('5. Rapid 30x sequential locale stress test without state desynchronization', (tester) async {
      await tester.pumpWidget(createTestEnvironment(home: const PostFeedScreen()));
      await tester.pumpAndSettle();

      const sequence = ['en', 'km', 'zh', 'km', 'en', 'zh', 'en', 'km', 'zh'];
      for (int i = 0; i < 30; i++) {
        final targetCode = sequence[i % sequence.length];
        localeVm.setLanguageCode(targetCode);
        await tester.pump(const Duration(milliseconds: 10));

        expect(localeVm.currentLanguageCode, equals(targetCode));
      }
      await tester.pumpAndSettle();

      final expectedLast = sequence[29 % sequence.length];
      expect(localeVm.currentLanguageCode, equals(expectedLast));
    });

    testWidgets('6. Robustness against unsupported locales and case normalization', (tester) async {
      expect(localeVm.locale, equals(const Locale('en')));

      // Attempt unsupported locales
      localeVm.setLocale(const Locale('de'));
      expect(localeVm.locale, equals(const Locale('en')));

      localeVm.setLocale(const Locale('fr'));
      expect(localeVm.locale, equals(const Locale('en')));

      localeVm.setLanguageCode('ja');
      expect(localeVm.locale, equals(const Locale('en')));

      // Uppercase and mixed case normalization
      localeVm.setLocale(const Locale('ZH'));
      expect(localeVm.locale, equals(const Locale('zh')));
      expect(localeVm.isChinese, isTrue);

      localeVm.setLocale(const Locale('Km'));
      expect(localeVm.locale, equals(const Locale('km')));
      expect(localeVm.isKhmer, isTrue);

      localeVm.setLocale(const Locale('EN'));
      expect(localeVm.locale, equals(const Locale('en')));
      expect(localeVm.isEnglish, isTrue);
    });
  });
}
