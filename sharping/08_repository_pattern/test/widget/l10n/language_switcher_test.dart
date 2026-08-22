import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/app.dart';
import 'package:repository_pattern/datasources/post_local_datasource.dart';
import 'package:repository_pattern/datasources/post_memory_cache.dart';
import 'package:repository_pattern/datasources/post_remote_datasource.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/post_view_model.dart';
import 'package:repository_pattern/presentation/view_models/showcase_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/widgets/showcase_header.dart';
import 'package:repository_pattern/presentation/views/post_feed_screen.dart';
import 'package:repository_pattern/presentation/views/widgets/app_language_switcher.dart';
import 'package:repository_pattern/repositories/post_repository_impl.dart';

void main() {
  group('3-Way Language Switcher Widget Tests', () {
    late LocaleViewModel localeVm;
    late ThemeViewModel themeVm;
    late PostViewModel postVm;
    late ShowcaseViewModel showcaseVm;

    setUp(() {
      localeVm = LocaleViewModel();
      themeVm = ThemeViewModel();
      showcaseVm = ShowcaseViewModel();
      final repo = PostRepositoryImpl(
        remoteDataSource: PostRemoteDataSource(),
        localDataSource: PostLocalDataSource(),
        memoryCache: PostMemoryCache(),
      );
      postVm = PostViewModel(repository: repo);
    });

    Widget createTestApp({required Widget home}) {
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

    testWidgets('AppLanguageSwitcher renders popup menu button and opens 3 options', (tester) async {
      await tester.pumpWidget(
        createTestApp(home: Scaffold(appBar: AppBar(actions: const [AppLanguageSwitcher()]))),
      );
      await tester.pumpAndSettle();

      // Find language switcher button
      final switcherBtn = find.byKey(const Key('btn_language_switcher'));
      expect(switcherBtn, findsOneWidget);

      // Open popup menu
      await tester.tap(switcherBtn);
      await tester.pumpAndSettle();

      // Verify all 3 options exist
      expect(find.byKey(const Key('btn_locale_en')), findsOneWidget);
      expect(find.byKey(const Key('btn_locale_km')), findsOneWidget);
      expect(find.byKey(const Key('btn_locale_zh')), findsOneWidget);
      expect(find.text('English (EN)'), findsOneWidget);
      expect(find.text('ខ្មែរ (KM)'), findsOneWidget);
      expect(find.text('中文 (ZH)'), findsOneWidget);
    });

    testWidgets('Toggling language to Khmer updates PostFeedScreen dynamic strings', (tester) async {
      await tester.pumpWidget(createTestApp(home: const PostFeedScreen()));
      await tester.pumpAndSettle();

      // Initially in English
      expect(find.text('Posts Feed'), findsOneWidget);
      expect(find.text('New Post'), findsOneWidget);

      // Open language switcher
      final switcherBtn = find.byKey(const Key('btn_language_switcher'));
      await tester.tap(switcherBtn);
      await tester.pumpAndSettle();

      // Tap Khmer
      await tester.tap(find.byKey(const Key('btn_locale_km')));
      await tester.pumpAndSettle();

      // Verify UI translated to Khmer
      expect(localeVm.currentLanguageCode, equals('km'));
      expect(find.text('ផ្ទាំងព័ត៌មានអត្ថបទ'), findsOneWidget);
      expect(find.text('អត្ថបទថ្មី'), findsOneWidget);
    });

    testWidgets('Toggling language to Chinese updates PostFeedScreen dynamic strings', (tester) async {
      await tester.pumpWidget(createTestApp(home: const PostFeedScreen()));
      await tester.pumpAndSettle();

      // Open language switcher
      final switcherBtn = find.byKey(const Key('btn_language_switcher'));
      await tester.tap(switcherBtn);
      await tester.pumpAndSettle();

      // Tap Chinese
      await tester.tap(find.byKey(const Key('btn_locale_zh')));
      await tester.pumpAndSettle();

      // Verify UI translated to Chinese
      expect(localeVm.currentLanguageCode, equals('zh'));
      expect(find.text('文章列表'), findsOneWidget);
      expect(find.text('新建文章'), findsOneWidget);
    });

    testWidgets('ShowcaseHeader integrates AppLanguageSwitcher and updates locale state', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          home: const Scaffold(
            body: ShowcaseHeader(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify header rendered with language switcher
      expect(find.byKey(const Key('btn_language_switcher')), findsOneWidget);

      // Tap switcher and select Chinese
      await tester.tap(find.byKey(const Key('btn_language_switcher')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_locale_zh')));
      await tester.pumpAndSettle();

      expect(localeVm.currentLanguageCode, equals('zh'));
      expect(localeVm.isChinese, isTrue);

      // Switch back to English
      await tester.tap(find.byKey(const Key('btn_language_switcher')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_locale_en')));
      await tester.pumpAndSettle();

      expect(localeVm.currentLanguageCode, equals('en'));
      expect(localeVm.isEnglish, isTrue);
    });
  });
}
