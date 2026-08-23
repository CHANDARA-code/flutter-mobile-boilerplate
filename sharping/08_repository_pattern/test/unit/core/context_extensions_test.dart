import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/core/extensions/extensions.dart';
import 'package:repository_pattern/core/services/app_toast_service.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/models/post_model.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/post_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/repositories/post_repository.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  group('Tier 1: Localization Context Extensions Unit Tests', () {
    test('LocaleViewModel cycleLocale cycles sequentially EN -> KM -> ZH -> EN', () {
      final vm = LocaleViewModel();
      expect(vm.locale, equals(const Locale('en')));
      expect(vm.currentLanguageCode, equals('en'));

      vm.cycleLocale();
      expect(vm.locale, equals(const Locale('km')));
      expect(vm.currentLanguageCode, equals('km'));

      vm.cycleLocale();
      expect(vm.locale, equals(const Locale('zh')));
      expect(vm.currentLanguageCode, equals('zh'));

      vm.cycleLocale();
      expect(vm.locale, equals(const Locale('en')));
      expect(vm.currentLanguageCode, equals('en'));
    });

    test('LocaleViewModel setLocale sets explicit valid locales and ignores unsupported ones', () {
      final vm = LocaleViewModel();
      vm.setLocale(const Locale('zh'));
      expect(vm.locale, equals(const Locale('zh')));
      expect(vm.currentLanguageCode, equals('zh'));

      vm.setLocale(const Locale('km'));
      expect(vm.locale, equals(const Locale('km')));
      expect(vm.currentLanguageCode, equals('km'));

      // If set to an unsupported locale, it is ignored and previous locale is kept
      vm.setLocale(const Locale('fr'));
      expect(vm.locale, equals(const Locale('km')));
      expect(vm.currentLanguageCode, equals('km'));
    });

    testWidgets('context.l10n resolves valid AppLocalizations across all supported locales', (
      WidgetTester tester,
    ) async {
      for (final locale in AppLocalizations.supportedLocales) {
        late AppLocalizations resolvedL10n;

        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Builder(
              builder: (BuildContext context) {
                resolvedL10n = context.l10n;
                return Text(resolvedL10n.postsFeedTitle);
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(resolvedL10n, isNotNull);
        if (locale.languageCode == 'en') {
          expect(resolvedL10n.postsFeedTitle, equals('Posts Feed'));
        } else if (locale.languageCode == 'km') {
          expect(resolvedL10n.postsFeedTitle, equals('ផ្ទាំងព័ត៌មានអត្ថបទ'));
        } else if (locale.languageCode == 'zh') {
          expect(resolvedL10n.postsFeedTitle, equals('文章列表'));
        }
      }
    });

    testWidgets('context.locale and context.currentLanguageCode read from LocaleViewModel', (
      WidgetTester tester,
    ) async {
      final localeVm = LocaleViewModel();
      late Locale resolvedLocale;
      late String resolvedCode;

      await tester.pumpWidget(
        ChangeNotifierProvider<LocaleViewModel>.value(
          value: localeVm,
          child: MaterialApp(
            home: Builder(
              builder: (BuildContext context) {
                resolvedLocale = context.locale;
                resolvedCode = context.currentLanguageCode;
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      expect(resolvedLocale, equals(const Locale('en')));
      expect(resolvedCode, equals('en'));
    });

    testWidgets('context.cycleLocale() and context.setLocale() invoke ViewModel methods', (
      WidgetTester tester,
    ) async {
      final localeVm = LocaleViewModel();

      await tester.pumpWidget(
        ChangeNotifierProvider<LocaleViewModel>.value(
          value: localeVm,
          child: MaterialApp(
            home: Builder(
              builder: (BuildContext context) {
                return Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => context.cycleLocale(),
                      child: const Text('Cycle'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.setLocale(const Locale('km')),
                      child: const Text('Set KM'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );

      expect(localeVm.currentLanguageCode, equals('en'));

      await tester.tap(find.text('Cycle'));
      await tester.pump();
      expect(localeVm.currentLanguageCode, equals('km'));

      await tester.tap(find.text('Set KM'));
      await tester.pump();
      expect(localeVm.currentLanguageCode, equals('km'));
    });
  });

  group('Tier 2: Theme Context Extensions Unit Tests', () {
    testWidgets('context.appTheme falls back to light theme when not registered in ThemeData', (
      WidgetTester tester,
    ) async {
      late AppThemeExtension resolvedTheme;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(),
          home: Builder(
            builder: (BuildContext context) {
              resolvedTheme = context.appTheme;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(
        resolvedTheme.cardBackground,
        equals(AppThemeExtension.light().cardBackground),
      );
      expect(
        resolvedTheme.primary,
        equals(AppThemeExtension.light().primary),
      );
    });

    testWidgets('context.appTheme returns custom/dark theme when registered in ThemeData', (
      WidgetTester tester,
    ) async {
      late AppThemeExtension resolvedTheme;
      final darkExtension = AppThemeExtension.dark();

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: <ThemeExtension<dynamic>>[darkExtension],
          ),
          home: Builder(
            builder: (BuildContext context) {
              resolvedTheme = context.appTheme;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(
        resolvedTheme.cardBackground,
        equals(darkExtension.cardBackground),
      );
      expect(
        resolvedTheme.primary,
        equals(darkExtension.primary),
      );
    });

    testWidgets('context.isDarkMode reflects ThemeViewModel state', (
      WidgetTester tester,
    ) async {
      final themeVm = ThemeViewModel();
      late bool isDark;

      await tester.pumpWidget(
        ChangeNotifierProvider<ThemeViewModel>.value(
          value: themeVm,
          child: MaterialApp(
            home: Builder(
              builder: (BuildContext context) {
                isDark = context.isDarkMode;
                return Text('Dark: $isDark');
              },
            ),
          ),
        ),
      );

      expect(isDark, isFalse);

      themeVm.setThemeMode(ThemeMode.dark);
      await tester.pump();
      expect(isDark, isTrue);
    });

    testWidgets('context.toggleTheme() and context.setThemeMode() invoke ThemeViewModel actions', (
      WidgetTester tester,
    ) async {
      final themeVm = ThemeViewModel();

      await tester.pumpWidget(
        ChangeNotifierProvider<ThemeViewModel>.value(
          value: themeVm,
          child: MaterialApp(
            home: Builder(
              builder: (BuildContext context) {
                return Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => context.toggleTheme(),
                      child: const Text('Toggle'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.setThemeMode(ThemeMode.system),
                      child: const Text('Set System'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );

      expect(themeVm.themeMode, equals(ThemeMode.light));

      await tester.tap(find.text('Toggle'));
      await tester.pump();
      expect(themeVm.themeMode, equals(ThemeMode.dark));

      await tester.tap(find.text('Set System'));
      await tester.pump();
      expect(themeVm.themeMode, equals(ThemeMode.system));
    });
  });

  group('Tier 3: Toast & Feedback Context Extensions Unit Tests', () {
    testWidgets('context toast methods call AppToastService with default and custom durations', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: AppToastService.messengerKey,
          home: Scaffold(
            body: Builder(
              builder: (BuildContext context) {
                return Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => context.showSuccess(
                        'Success Msg',
                        duration: const Duration(seconds: 1),
                      ),
                      child: const Text('Success'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.showError(
                        'Error Msg',
                        duration: const Duration(seconds: 4),
                      ),
                      child: const Text('Error'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.showWarning('Warning Msg'),
                      child: const Text('Warning'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.showInfo('Info Msg'),
                      child: const Text('Info'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.dismissToast(),
                      child: const Text('Dismiss'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );

      // Verify Success
      await tester.tap(find.text('Success'));
      await tester.pump();
      expect(find.text('Success Msg'), findsOneWidget);

      // Verify Error
      await tester.tap(find.text('Error'));
      await tester.pump();
      expect(find.text('Error Msg'), findsOneWidget);

      // Verify Warning
      await tester.tap(find.text('Warning'));
      await tester.pump();
      expect(find.text('Warning Msg'), findsOneWidget);

      // Verify Info
      await tester.tap(find.text('Info'));
      await tester.pump();
      expect(find.text('Info Msg'), findsOneWidget);

      // Verify Dismiss
      await tester.tap(find.text('Dismiss'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Info Msg'), findsNothing);
    });
  });

  group('Tier 4: Fine-Grained Selectors & Actions Unit Tests', () {
    late MockPostRepository mockRepo;
    late PostViewModel postVm;

    setUp(() {
      mockRepo = MockPostRepository();
      when(() => mockRepo.isOnline).thenReturn(true);
      when(
        () => mockRepo.getPosts(
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer(
        (_) async => <PostModel>[
          PostModel(
            id: '1',
            title: 'Sample Title',
            body: 'Sample Body',
            author: 'Author',
            isFavorite: false,
            createdAt: DateTime(2026, 1, 1),
            dataSourceOrigin: '🌐 Cloud API',
          ),
        ],
      );
      postVm = PostViewModel(repository: mockRepo);
    });

    testWidgets('context.selectPost extracts arbitrary slice from PostViewModel', (
      WidgetTester tester,
    ) async {
      late String query;
      late bool online;

      await tester.pumpWidget(
        ChangeNotifierProvider<PostViewModel>.value(
          value: postVm,
          child: MaterialApp(
            home: Builder(
              builder: (BuildContext context) {
                query = context.selectPost<String>((PostViewModel vm) => vm.searchQuery);
                online = context.selectPost<bool>((PostViewModel vm) => vm.isOnline);
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      expect(query, equals(''));
      expect(online, isTrue);

      postVm.setSearchQuery('Flutter');
      await tester.pump();
      expect(query, equals('Flutter'));
    });

    testWidgets('context.isPostsLoading, postCount, and postError extract respective slices', (
      WidgetTester tester,
    ) async {
      late bool loading;
      late int count;
      late String? error;

      await tester.pumpWidget(
        ChangeNotifierProvider<PostViewModel>.value(
          value: postVm,
          child: MaterialApp(
            home: Builder(
              builder: (BuildContext context) {
                loading = context.isPostsLoading;
                count = context.postCount;
                error = context.postError;
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      expect(loading, isFalse);
      expect(count, equals(0));
      expect(error, isNull);
    });

    testWidgets('context.refreshPosts triggers repository fetch with forceRefresh=true', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<PostViewModel>.value(
          value: postVm,
          child: MaterialApp(
            home: Builder(
              builder: (BuildContext context) {
                return ElevatedButton(
                  onPressed: () => context.refreshPosts(),
                  child: const Text('Refresh'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Refresh'));
      await tester.pumpAndSettle();

      verify(() => mockRepo.getPosts(forceRefresh: true)).called(1);
      expect(postVm.posts.length, equals(1));
    });
  });

  group('Tier 5: Responsive Spacing Context Extension Unit & Widget Tests', () {
    testWidgets('context.responsiveSpacing resolves compact tier (<768px)', (
      WidgetTester tester,
    ) async {
      late ResponsiveSpacing resolved;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(390.0, 844.0)),
          child: Builder(
            builder: (BuildContext context) {
              resolved = context.responsiveSpacing;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(resolved, equals(ResponsiveSpacing.compact));
      expect(resolved.tier, equals(ResponsiveSpacingTier.compact));
      expect(resolved.gutter, equals(12.0));
      expect(resolved.pagePadding, equals(const EdgeInsets.all(16.0)));
      expect(resolved.cardPadding, equals(const EdgeInsets.all(12.0)));
    });

    testWidgets('context.responsiveSpacing resolves regular tier (768–1200px)', (
      WidgetTester tester,
    ) async {
      late ResponsiveSpacing resolved;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(1024.0, 768.0)),
          child: Builder(
            builder: (BuildContext context) {
              resolved = context.responsiveSpacing;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(resolved, equals(ResponsiveSpacing.regular));
      expect(resolved.tier, equals(ResponsiveSpacingTier.regular));
      expect(resolved.gutter, equals(16.0));
      expect(resolved.pagePadding, equals(const EdgeInsets.all(24.0)));
      expect(resolved.cardPadding, equals(const EdgeInsets.all(16.0)));
    });

    testWidgets('context.responsiveSpacing resolves expanded tier (>1200px)', (
      WidgetTester tester,
    ) async {
      late ResponsiveSpacing resolved;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(1440.0, 900.0)),
          child: Builder(
            builder: (BuildContext context) {
              resolved = context.responsiveSpacing;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(resolved, equals(ResponsiveSpacing.expanded));
      expect(resolved.tier, equals(ResponsiveSpacingTier.expanded));
      expect(resolved.gutter, equals(24.0));
      expect(resolved.pagePadding, equals(const EdgeInsets.all(32.0)));
      expect(resolved.cardPadding, equals(const EdgeInsets.all(24.0)));
    });
  });
}

