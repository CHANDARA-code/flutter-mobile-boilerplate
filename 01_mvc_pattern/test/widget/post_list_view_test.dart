import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mvc_pattern/controllers/post_controller.dart';
import 'package:mvc_pattern/l10n/app_localizations.dart';
import 'package:mvc_pattern/views/post_list_view.dart';

void main() {
  group('PostListView Widget Tests (R2)', () {
    late PostController controller;

    setUp(() {
      controller = PostController();
    });

    tearDown(() {
      controller.dispose();
    });

    Widget createTestableWidget() {
      return MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: PostListView(controller: controller),
      );
    }

    testWidgets('renders loading indicator when controller is loading', (tester) async {
      // Intentionally do not await so we see loading state
      controller.fetchPosts();

      await tester.pumpWidget(createTestableWidget());
      await tester.pump();

      expect(find.byKey(const Key('loading_indicator')), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byKey(const Key('loading_indicator')), findsNothing);
    });

    testWidgets('renders post cards with title, author, snippet, and origin chips', (tester) async {
      controller.fetchPosts();
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byKey(const Key('posts_list_view')), findsOneWidget);
      expect(find.text('Understanding MVC in Flutter'), findsOneWidget);
      expect(find.text('By Alice Johnson'), findsOneWidget);
      expect(find.text('State Management Fundamentals'), findsOneWidget);
      expect(find.text('By Bob Smith'), findsOneWidget);
      expect(find.text('Local Memory'), findsWidgets);
    });

    testWidgets('filters posts via search field and restores list on clear', (tester) async {
      controller.fetchPosts();
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(const Duration(milliseconds: 50));

      // Enter search query
      await tester.enterText(find.byKey(const Key('search_field')), 'Declarative');
      await tester.pump();

      expect(find.text('Declarative UI Best Practices'), findsOneWidget);
      expect(find.text('Understanding MVC in Flutter'), findsNothing);
      expect(find.text('State Management Fundamentals'), findsNothing);

      // Clear search button appears
      expect(find.byKey(const Key('clear_search_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('clear_search_button')));
      await tester.pump();

      // All posts restored
      expect(find.text('Understanding MVC in Flutter'), findsOneWidget);
      expect(find.text('State Management Fundamentals'), findsOneWidget);
      expect(find.text('Declarative UI Best Practices'), findsOneWidget);
    });

    testWidgets('shows empty state when search query matches nothing', (tester) async {
      controller.fetchPosts();
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(const Duration(milliseconds: 50));

      await tester.enterText(find.byKey(const Key('search_field')), 'nonexistent query 12345');
      await tester.pump();

      expect(find.byKey(const Key('empty_state')), findsOneWidget);
      expect(find.textContaining('No posts found matching'), findsOneWidget);
    });

    testWidgets('renders error banner and handles retry action', (tester) async {
      controller.fetchPosts(simulateError: true);
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byKey(const Key('error_banner')), findsOneWidget);
      expect(find.text('Failed to load posts. Please try again.'), findsOneWidget);
      expect(find.byKey(const Key('retry_button')), findsOneWidget);

      // Tap retry button
      await tester.tap(find.byKey(const Key('retry_button')));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byKey(const Key('error_banner')), findsNothing);
      expect(find.byKey(const Key('posts_list_view')), findsOneWidget);
    });

    testWidgets('toggles favorite icon state when favorite button is pressed', (tester) async {
      controller.fetchPosts();
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(const Duration(milliseconds: 50));

      // post_2 is initially not favorite (Icons.favorite_border)
      final post2 = controller.posts[1];
      expect(post2.isFavorite, isFalse);

      final favButtonFinder = find.byKey(Key('favorite_button_${post2.id}'));
      expect(favButtonFinder, findsOneWidget);

      await tester.tap(favButtonFinder);
      await tester.pump();

      expect(controller.posts[1].isFavorite, isTrue);
    });

    testWidgets('opens create post dialog, fills inputs, and creates post', (tester) async {
      controller.fetchPosts();
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(const Duration(milliseconds: 50));

      // Tap FAB
      await tester.tap(find.byKey(const Key('create_post_fab')));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key('create_post_dialog')), findsOneWidget);

      // Fill in fields
      await tester.enterText(find.byKey(const Key('post_title_input')), 'Widget Test Post');
      await tester.enterText(find.byKey(const Key('post_author_input')), 'QA Engineer');
      await tester.enterText(find.byKey(const Key('post_body_input')), 'Comprehensive test verification');

      // Save
      await tester.tap(find.byKey(const Key('dialog_save_button')));
      await tester.pump(const Duration(milliseconds: 300));

      // Verify dialog is dismissed and new post card is rendered
      expect(find.byKey(const Key('create_post_dialog')), findsNothing);
      expect(find.text('Widget Test Post'), findsOneWidget);
      expect(find.text('By QA Engineer'), findsOneWidget);
    });
  });
}
