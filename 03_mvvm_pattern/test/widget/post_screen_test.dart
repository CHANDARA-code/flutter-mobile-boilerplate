import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mvvm_pattern/l10n/app_localizations.dart';
import 'package:mvvm_pattern/repositories/post_repository.dart';
import 'package:mvvm_pattern/view_models/post_view_model.dart';
import 'package:mvvm_pattern/views/post_screen.dart';

void main() {
  group('PostScreen Widget Tests (R2 - MVVM ListenableBuilder)', () {
    late PostRepositoryImpl repository;
    late PostViewModel viewModel;

    setUp(() {
      repository = PostRepositoryImpl();
      viewModel = PostViewModel(repository: repository);
    });

    tearDown(() {
      viewModel.dispose();
    });

    Widget createTestableWidget() {
      return MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: PostScreen(viewModel: viewModel),
      );
    }

    testWidgets('renders loading spinner while loading posts', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(); // Frame without settling

      expect(find.byKey(const Key('loading_indicator')), findsOneWidget);

      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byKey(const Key('loading_indicator')), findsNothing);
    });

    testWidgets('renders post cards with title, author, body, origin badge, and buttons', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byKey(const Key('posts_list_view')), findsOneWidget);
      expect(find.text('Reactive Architecture with MVVM'), findsOneWidget);
      expect(find.text('By Alice Johnson'), findsOneWidget);
      expect(find.text('Observable State & ListenableBuilder'), findsOneWidget);
      expect(find.text('By Bob Smith'), findsOneWidget);
      expect(find.text('Repository Pattern & Dependency Inversion'), findsOneWidget);
    });

    testWidgets('filters posts via search input and clears filter with clear button', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 50));

      await tester.enterText(find.byKey(const Key('search_field')), 'Dependency');
      await tester.pumpAndSettle();
      await tester.pump();

      expect(find.text('Repository Pattern & Dependency Inversion'), findsOneWidget);
      expect(find.text('Reactive Architecture with MVVM'), findsNothing);

      // Clear button
      await tester.tap(find.byKey(const Key('clear_search_button')));
      await tester.pumpAndSettle();
      await tester.pump();

      expect(find.text('Reactive Architecture with MVVM'), findsOneWidget);
      expect(find.text('Observable State & ListenableBuilder'), findsOneWidget);
    });

    testWidgets('renders empty state when search produces no matches', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 50));

      await tester.enterText(find.byKey(const Key('search_field')), 'unknown_query_404');
      await tester.pumpAndSettle();
      await tester.pump();

      expect(find.byKey(const Key('empty_state')), findsOneWidget);
      expect(find.text('No posts found matching "unknown_query_404"'), findsOneWidget);
    });

    testWidgets('renders error banner and recovers on retry', (tester) async {
      repository.shouldSimulateError = true;

      await tester.pumpWidget(createTestableWidget());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('error_banner')), findsOneWidget);
      expect(find.byKey(const Key('retry_button')), findsOneWidget);

      // Fix error and tap retry
      repository.shouldSimulateError = false;
      await tester.tap(find.byKey(const Key('retry_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('error_banner')), findsNothing);
      expect(find.byKey(const Key('posts_list_view')), findsOneWidget);
    });

    testWidgets('toggles favorite on post card', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pumpAndSettle();

      final post2 = viewModel.posts[1];
      expect(post2.isFavorite, isFalse);

      final favBtn = find.byKey(Key('favorite_button_${post2.id}'));
      await tester.tap(favBtn);
      await tester.pumpAndSettle();

      expect(viewModel.posts[1].isFavorite, isTrue);
    });

    testWidgets('deletes post from card button', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pumpAndSettle();

      final initialCount = viewModel.posts.length;
      final targetId = viewModel.posts.first.id;

      await tester.tap(find.byKey(Key('delete_button_$targetId')));
      await tester.pumpAndSettle();

      expect(viewModel.posts.length, initialCount - 1);
    });

    testWidgets('opens create post dialog modal, enters data, and saves post', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('create_post_fab')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('create_post_dialog')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('post_title_input')), 'MVVM Created Post');
      await tester.enterText(find.byKey(const Key('post_author_input')), 'MVVM Tester');
      await tester.enterText(find.byKey(const Key('post_body_input')), 'Body of MVVM post');

      await tester.tap(find.byKey(const Key('dialog_save_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('create_post_dialog')), findsNothing);
      expect(find.text('MVVM Created Post'), findsOneWidget);
      expect(find.text('By MVVM Tester'), findsOneWidget);
    });
  });
}
