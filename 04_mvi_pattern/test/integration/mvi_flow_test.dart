import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mvi_pattern/main.dart';
import 'package:mvi_pattern/mvi/post_intent.dart';
import 'package:mvi_pattern/mvi/post_state.dart';
import 'package:mvi_pattern/mvi/post_store.dart';

class FlowIntegrationPostRepository implements PostRepository {
  final List<PostModel> _data = [
    PostModel(
      id: 'post_101',
      title: 'First Integration Post',
      body: 'Testing the full MVI pipeline',
      author: 'Integration Tester',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
    ),
    PostModel(
      id: 'post_102',
      title: 'Second Integration Post',
      body: 'Checking search and favorite interactions',
      author: 'QA Lead',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 2),
    ),
  ];

  bool simulateError = false;

  @override
  Future<List<PostModel>> getPosts({bool forceRefresh = false}) async {
    await Future<void>.delayed(Duration.zero);
    if (simulateError) {
      throw Exception('Integration Network Outage');
    }
    return List<PostModel>.from(_data);
  }

  @override
  Future<PostModel> createPost({
    required String title,
    required String body,
    required String author,
  }) async {
    await Future<void>.delayed(Duration.zero);
    if (simulateError) {
      throw Exception('Failed to create post during outage');
    }
    final created = PostModel(
      id: 'post_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      author: author,
      isFavorite: false,
      createdAt: DateTime.now(),
      dataSourceOrigin: 'Local Memory',
    );
    _data.insert(0, created);
    return created;
  }
}

void main() {
  group('R4: MVI Full User Flow Integration Tests', () {
    testWidgets('Full End-to-End User Flow: Load -> Search -> Favorite -> Create -> Error Recovery', (tester) async {
      final repository = FlowIntegrationPostRepository();
      final store = PostStore(repository: repository);

      // 1. App Startup
      await tester.pumpWidget(MviApp(store: store));
      await tester.pump(const Duration(milliseconds: 50));

      // Verify posts are rendered from initial load
      expect(find.byKey(const Key('post_card_post_101')), findsOneWidget);
      expect(find.byKey(const Key('post_card_post_102')), findsOneWidget);
      expect(find.text('First Integration Post'), findsOneWidget);
      expect(find.text('Second Integration Post'), findsOneWidget);

      // 2. Search filtering
      await tester.enterText(find.byKey(const Key('search_text_field')), 'First');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('post_card_post_101')), findsOneWidget);
      expect(find.byKey(const Key('post_card_post_102')), findsNothing);

      // Clear search
      await tester.tap(find.byKey(const Key('clear_search_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('post_card_post_101')), findsOneWidget);
      expect(find.byKey(const Key('post_card_post_102')), findsOneWidget);

      // 3. Favorite toggling
      final iconBefore = tester.widget<Icon>(find.byKey(const Key('favorite_icon_post_101')));
      expect(iconBefore.icon, equals(Icons.favorite_border));

      await tester.tap(find.byKey(const Key('favorite_button_post_101')));
      await tester.pumpAndSettle();

      final iconAfter = tester.widget<Icon>(find.byKey(const Key('favorite_icon_post_101')));
      expect(iconAfter.icon, equals(Icons.favorite));

      // 4. Create Post Dialog Flow
      await tester.tap(find.byKey(const Key('create_post_fab')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('create_post_title_field')), 'Newly Created MVI Article');
      await tester.enterText(find.byKey(const Key('create_post_body_field')), 'Architecture test passed smoothly');
      await tester.enterText(find.byKey(const Key('create_post_author_field')), 'Super Developer');

      await tester.tap(find.byKey(const Key('submit_create_button')));
      await tester.pumpAndSettle();

      expect(find.text('Newly Created MVI Article'), findsOneWidget);
      expect(find.text('By Super Developer'), findsOneWidget);

      // 5. Asynchronous Error Recovery Flow
      repository.simulateError = true;
      // Trigger refresh or load with simulated error
      await store.processIntent(const LoadPostsIntent(forceRefresh: true));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('error_banner')), findsOneWidget);
      expect(find.text('Integration Network Outage'), findsOneWidget);

      // Recover by fixing repository and tapping retry
      repository.simulateError = false;
      await tester.tap(find.byKey(const Key('retry_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('error_banner')), findsNothing);
      expect(find.text('Newly Created MVI Article'), findsOneWidget);
    });
  });
}
