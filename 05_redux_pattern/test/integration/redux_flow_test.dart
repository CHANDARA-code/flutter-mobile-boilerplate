import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redux_pattern/main.dart';
import 'package:redux_pattern/redux/actions.dart';
import 'package:redux_pattern/redux/app_state.dart';
import 'package:redux_pattern/redux/middleware.dart';
import 'package:redux_pattern/redux/reducers.dart';
import 'package:redux_pattern/redux/store.dart';

class FlowIntegrationReduxRepository implements PostRepository {
  final List<PostModel> _posts = [
    PostModel(
      id: 'redux_flow_1',
      title: 'Redux Flow Post 1',
      body: 'Testing complete redux pipeline',
      author: 'Redux Tester',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
    ),
    PostModel(
      id: 'redux_flow_2',
      title: 'Redux Flow Post 2',
      body: 'Testing search and toggle favorite flow',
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
      throw Exception('Redux Network Fetch Error');
    }
    return List<PostModel>.from(_posts);
  }

  @override
  Future<PostModel> createPost({
    required String title,
    required String body,
    required String author,
  }) async {
    await Future<void>.delayed(Duration.zero);
    if (simulateError) {
      throw Exception('Redux Create Post Error');
    }
    final created = PostModel(
      id: 'redux_flow_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      author: author,
      isFavorite: false,
      createdAt: DateTime.now(),
      dataSourceOrigin: 'Local Memory',
    );
    _posts.insert(0, created);
    return created;
  }
}

void main() {
  group('R4: Redux Full User Flow Integration Tests', () {
    testWidgets('Full Redux Integration Flow: Boot -> Fetch -> Search -> Favorite -> Create -> Error Recovery', (tester) async {
      final repository = FlowIntegrationReduxRepository();
      final store = Store<AppState>(
        reducer: appReducer,
        initialState: AppState.initial(),
        middleware: [createPostsMiddleware(repository: repository)],
      );

      // 1. App Startup
      await tester.pumpWidget(ReduxApp(store: store));
      await tester.pumpAndSettle();

      // Verify posts rendered from initial fetch
      expect(find.byKey(const Key('post_card_redux_flow_1')), findsOneWidget);
      expect(find.byKey(const Key('post_card_redux_flow_2')), findsOneWidget);
      expect(find.text('Redux Flow Post 1'), findsOneWidget);
      expect(find.text('Redux Flow Post 2'), findsOneWidget);

      // 2. Search query filter
      await tester.enterText(find.byKey(const Key('search_text_field')), 'Post 1');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('post_card_redux_flow_1')), findsOneWidget);
      expect(find.byKey(const Key('post_card_redux_flow_2')), findsNothing);

      // Clear search
      await tester.tap(find.byKey(const Key('clear_search_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('post_card_redux_flow_1')), findsOneWidget);
      expect(find.byKey(const Key('post_card_redux_flow_2')), findsOneWidget);

      // 3. Favorite toggle
      final favIconBefore = tester.widget<Icon>(find.byKey(const Key('favorite_icon_redux_flow_1')));
      expect(favIconBefore.icon, equals(Icons.favorite_border));

      await tester.tap(find.byKey(const Key('favorite_button_redux_flow_1')));
      await tester.pumpAndSettle();

      final favIconAfter = tester.widget<Icon>(find.byKey(const Key('favorite_icon_redux_flow_1')));
      expect(favIconAfter.icon, equals(Icons.favorite));

      // 4. Create Post modal flow
      await tester.tap(find.byKey(const Key('create_post_fab')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('create_post_title_field')), 'Full Integration Redux Post');
      await tester.enterText(find.byKey(const Key('create_post_body_field')), 'Created seamlessly via Redux middleware');
      await tester.enterText(find.byKey(const Key('create_post_author_field')), 'Redux Maestro');

      await tester.tap(find.byKey(const Key('submit_create_button')));
      await tester.pumpAndSettle();

      expect(find.text('Full Integration Redux Post'), findsOneWidget);
      expect(find.text('By Redux Maestro'), findsOneWidget);

      // 5. Error Recovery flow
      repository.simulateError = true;
      store.dispatch(const FetchPostsAction(forceRefresh: true));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('error_banner')), findsOneWidget);
      expect(find.text('Redux Network Fetch Error'), findsOneWidget);

      // Recover via retry
      repository.simulateError = false;
      await tester.tap(find.byKey(const Key('retry_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('error_banner')), findsNothing);
      expect(find.text('Full Integration Redux Post'), findsOneWidget);

      store.dispose();
    });
  });
}
