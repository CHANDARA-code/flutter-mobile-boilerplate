import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_pattern/main.dart';
import 'package:mvp_pattern/presenters/post_presenter.dart';

void main() {
  group('MVP Full User Flow Integration Test (R4)', () {
    testWidgets('Complete user journey: Attach View -> Initial Load -> Search -> Favorite -> Create -> Error Recovery',
        (tester) async {
      final presenter = PostPresenter();

      // Launch root MVP app
      await tester.pumpWidget(MvpApp(presenter: presenter));
      await tester.pump(const Duration(milliseconds: 50));

      // Step 1: Initial feed loaded
      expect(find.text('Mastering Model-View-Presenter in Flutter'), findsOneWidget);
      expect(find.text('Passive View Architecture'), findsOneWidget);
      expect(find.text('Pure Unit Testing with Mock Contracts'), findsOneWidget);

      // Step 2: Search filtering
      await tester.enterText(find.byKey(const Key('search_field')), 'Passive');
      await tester.pumpAndSettle();

      expect(find.text('Passive View Architecture'), findsOneWidget);
      expect(find.text('Mastering Model-View-Presenter in Flutter'), findsNothing);

      // Clear search
      await tester.tap(find.byKey(const Key('clear_search_button')));
      await tester.pumpAndSettle();
      expect(find.text('Mastering Model-View-Presenter in Flutter'), findsOneWidget);

      // Step 3: Favorite toggle
      final favButton = find.byKey(const Key('favorite_button_mvp_2'));
      await tester.tap(favButton);
      await tester.pumpAndSettle();

      final post2 = presenter.allPosts.firstWhere((p) => p.id == 'mvp_2');
      expect(post2.isFavorite, isTrue);

      // Step 4: Create new post via modal dialog
      await tester.tap(find.byKey(const Key('create_post_fab')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('post_title_input')), 'MVP Flow E2E Post');
      await tester.enterText(find.byKey(const Key('post_author_input')), 'Tester MVP');
      await tester.enterText(find.byKey(const Key('post_body_input')), 'E2E verified body for MVP');

      await tester.tap(find.byKey(const Key('dialog_save_button')));
      await tester.pumpAndSettle();

      expect(find.text('MVP Flow E2E Post'), findsOneWidget);
      expect(find.text('By Tester MVP'), findsOneWidget);

      // Step 5: Error recovery flow
      presenter.loadPosts(simulateError: true);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('error_banner')), findsOneWidget);
      expect(find.text('Failed to load posts from server.'), findsOneWidget);

      // Tap retry button to recover
      await tester.tap(find.byKey(const Key('retry_button')));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('error_banner')), findsNothing);
      expect(find.byKey(const Key('posts_list_view')), findsOneWidget);
    });
  });
}
