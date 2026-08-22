import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mvc_pattern/controllers/post_controller.dart';
import 'package:mvc_pattern/main.dart';

void main() {
  group('MVC Full User Flow Integration Test (R4)', () {
    testWidgets('Complete user journey: Boot -> Seed -> Search -> Filter -> Favorite -> Create -> Detail -> Delete',
        (tester) async {
      final controller = PostController()..fetchPosts();

      // Launch full app
      await tester.pumpWidget(MvcApp(controller: controller));
      await tester.pumpAndSettle();

      // Step 1: Verify Initial Posts Rendered
      expect(find.text('Understanding MVC in Flutter'), findsOneWidget);
      expect(find.text('State Management Fundamentals'), findsOneWidget);
      expect(find.text('Declarative UI Best Practices'), findsOneWidget);

      // Step 2: Search Query Flow
      await tester.enterText(find.byKey(const Key('search_field')), 'State');
      await tester.pumpAndSettle();

      expect(find.text('State Management Fundamentals'), findsOneWidget);
      expect(find.text('Understanding MVC in Flutter'), findsNothing);
      expect(find.text('Declarative UI Best Practices'), findsNothing);

      // Clear search
      await tester.tap(find.byKey(const Key('clear_search_button')));
      await tester.pumpAndSettle();
      expect(find.text('Understanding MVC in Flutter'), findsOneWidget);

      // Step 3: Favorite Mutation Flow
      final favButton = find.byKey(const Key('favorite_button_post_2'));
      expect(favButton, findsOneWidget);
      await tester.tap(favButton);
      await tester.pumpAndSettle();

      final post2 = controller.posts.firstWhere((p) => p.id == 'post_2');
      expect(post2.isFavorite, isTrue);

      // Step 4: Create Post Modal Flow
      await tester.tap(find.byKey(const Key('create_post_fab')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('create_post_dialog')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('post_title_input')), 'Integration Test Post');
      await tester.enterText(find.byKey(const Key('post_author_input')), 'E2E Tester');
      await tester.enterText(find.byKey(const Key('post_body_input')), 'End-to-End verified content flow');

      await tester.tap(find.byKey(const Key('dialog_save_button')));
      await tester.pumpAndSettle();

      expect(find.text('Integration Test Post'), findsOneWidget);
      expect(find.text('By E2E Tester'), findsOneWidget);

      // Step 5: Navigate to Post Detail View
      await tester.tap(find.text('Integration Test Post'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('detail_title')), findsOneWidget);
      expect(find.text('End-to-End verified content flow'), findsOneWidget);

      // Step 6: Delete Post from Detail View
      await tester.tap(find.byKey(const Key('detail_delete_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('delete_confirm_dialog')), findsOneWidget);
      await tester.tap(find.byKey(const Key('dialog_confirm_delete_button')));
      await tester.pumpAndSettle();

      // Back on list screen, verify deleted post is gone
      expect(find.text('Integration Test Post'), findsNothing);
    });
  });
}
