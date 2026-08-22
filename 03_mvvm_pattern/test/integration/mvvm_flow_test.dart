import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mvvm_pattern/main.dart';
import 'package:mvvm_pattern/repositories/post_repository.dart';
import 'package:mvvm_pattern/view_models/post_view_model.dart';

void main() {
  group('MVVM Full User Flow Integration Test (R4)', () {
    testWidgets('Complete user journey: Boot -> Seed -> Search -> Filter -> Favorite -> Create -> Error Recovery',
        (tester) async {
      final repository = PostRepositoryImpl();
      final viewModel = PostViewModel(repository: repository);

      // Launch root MVVM App
      await tester.pumpWidget(MvvmApp(viewModel: viewModel));
      await tester.pump(const Duration(milliseconds: 50));

      // Step 1: Initial feed loaded
      expect(find.text('Reactive Architecture with MVVM'), findsOneWidget);
      expect(find.text('Observable State & ListenableBuilder'), findsOneWidget);
      expect(find.text('Repository Pattern & Dependency Inversion'), findsOneWidget);

      // Step 2: Search filtering
      await tester.enterText(find.byKey(const Key('search_field')), 'ListenableBuilder');
      await tester.pumpAndSettle();

      expect(find.text('Observable State & ListenableBuilder'), findsOneWidget);
      expect(find.text('Reactive Architecture with MVVM'), findsNothing);

      // Clear search
      await tester.tap(find.byKey(const Key('clear_search_button')));
      await tester.pumpAndSettle();
      expect(find.text('Reactive Architecture with MVVM'), findsOneWidget);

      // Step 3: Favorite toggle
      final favButton = find.byKey(const Key('favorite_button_mvvm_2'));
      await tester.tap(favButton);
      await tester.pumpAndSettle();

      final post2 = viewModel.posts.firstWhere((p) => p.id == 'mvvm_2');
      expect(post2.isFavorite, isTrue);

      // Step 4: Create new post via dialog modal
      await tester.tap(find.byKey(const Key('create_post_fab')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('post_title_input')), 'MVVM Flow E2E Post');
      await tester.enterText(find.byKey(const Key('post_author_input')), 'Tester MVVM');
      await tester.enterText(find.byKey(const Key('post_body_input')), 'E2E verified body for MVVM');

      await tester.tap(find.byKey(const Key('dialog_save_button')));
      await tester.pumpAndSettle();

      expect(find.text('MVVM Flow E2E Post'), findsOneWidget);
      expect(find.text('By Tester MVVM'), findsOneWidget);

      // Step 5: Delete post
      final createdPost = viewModel.posts.first;
      expect(createdPost.title, 'MVVM Flow E2E Post');

      await tester.tap(find.byKey(Key('delete_button_${createdPost.id}')));
      await tester.pumpAndSettle();

      expect(find.text('MVVM Flow E2E Post'), findsNothing);

      // Step 6: Error recovery flow
      repository.shouldSimulateError = true;
      await viewModel.loadPosts(forceRefresh: true);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('error_banner')), findsOneWidget);

      // Fix error and retry
      repository.shouldSimulateError = false;
      await tester.tap(find.byKey(const Key('retry_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('error_banner')), findsNothing);
      expect(find.byKey(const Key('posts_list_view')), findsOneWidget);
    });
  });
}
