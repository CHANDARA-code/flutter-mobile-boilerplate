import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_pattern/l10n/app_localizations.dart';
import 'package:mvp_pattern/presenters/post_presenter.dart';
import 'package:mvp_pattern/views/post_screen.dart';

void main() {
  group('PostScreen Widget Tests (R2 - Passive View)', () {
    late PostPresenter presenter;

    setUp(() {
      presenter = PostPresenter();
    });

    Widget createTestableWidget() {
      return MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: PostScreen(presenter: presenter),
      );
    }

    testWidgets('renders loading spinner on initial load', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(); // Pump frame without settling

      expect(find.byKey(const Key('loading_indicator')), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byKey(const Key('loading_indicator')), findsNothing);
    });

    testWidgets('renders list of post cards with title, author, body, origin badge, and buttons', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byKey(const Key('posts_list_view')), findsOneWidget);
      expect(find.text('Mastering Model-View-Presenter in Flutter'), findsOneWidget);
      expect(find.text('By Alice Johnson'), findsOneWidget);
      expect(find.text('Passive View Architecture'), findsOneWidget);
      expect(find.text('By Bob Smith'), findsOneWidget);
      expect(find.text('Pure Unit Testing with Mock Contracts'), findsOneWidget);
    });

    testWidgets('delegates search input to presenter and updates passive view', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(const Duration(milliseconds: 50));

      // Enter query
      await tester.enterText(find.byKey(const Key('search_field')), 'Pure Unit Testing');
      await tester.pump();

      expect(find.text('Pure Unit Testing with Mock Contracts'), findsOneWidget);
      expect(find.text('Mastering Model-View-Presenter in Flutter'), findsNothing);

      // Clear search
      await tester.tap(find.byKey(const Key('clear_search_button')));
      await tester.pump();

      expect(find.text('Mastering Model-View-Presenter in Flutter'), findsOneWidget);
      expect(find.text('Passive View Architecture'), findsOneWidget);
    });

    testWidgets('renders empty state when query returns no posts', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(const Duration(milliseconds: 50));

      await tester.enterText(find.byKey(const Key('search_field')), 'xyz_no_matches_found_99');
      await tester.pump();

      expect(find.byKey(const Key('empty_state')), findsOneWidget);
      expect(find.text('No posts found.'), findsOneWidget);
    });

    testWidgets('renders error banner and calls retry on retry button press', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(const Duration(milliseconds: 50));

      // Trigger error on presenter
      presenter.loadPosts(simulateError: true);
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byKey(const Key('error_banner')), findsOneWidget);
      expect(find.text('Failed to load posts from server.'), findsOneWidget);
      expect(find.byKey(const Key('retry_button')), findsOneWidget);

      // Tap retry
      await tester.tap(find.byKey(const Key('retry_button')));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byKey(const Key('error_banner')), findsNothing);
      expect(find.byKey(const Key('posts_list_view')), findsOneWidget);
    });

    testWidgets('toggles favorite on card button press', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(const Duration(milliseconds: 50));

      final post2 = presenter.allPosts[1];
      expect(post2.isFavorite, isFalse);

      final favButton = find.byKey(Key('favorite_button_${post2.id}'));
      expect(favButton, findsOneWidget);

      await tester.tap(favButton);
      await tester.pump();

      expect(presenter.allPosts[1].isFavorite, isTrue);
    });

    testWidgets('deletes post when delete button on card is pressed', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(const Duration(milliseconds: 50));

      final initialLength = presenter.allPosts.length;
      final targetId = presenter.allPosts.first.id;

      await tester.tap(find.byKey(Key('delete_button_$targetId')));
      await tester.pump();

      expect(presenter.allPosts.length, initialLength - 1);
    });

    testWidgets('opens create post dialog modal, enters inputs, and submits new post', (tester) async {
      await tester.pumpWidget(createTestableWidget());
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.byKey(const Key('create_post_fab')));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key('create_post_dialog')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('post_title_input')), 'Created via MVP Dialog');
      await tester.enterText(find.byKey(const Key('post_author_input')), 'Presenter User');
      await tester.enterText(find.byKey(const Key('post_body_input')), 'Body of new MVP post');

      await tester.tap(find.byKey(const Key('dialog_save_button')));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key('create_post_dialog')), findsNothing);
      expect(find.text('Created via MVP Dialog'), findsOneWidget);
      expect(find.text('By Presenter User'), findsOneWidget);
    });
  });
}
