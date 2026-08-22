import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redux_pattern/redux/actions.dart';
import 'package:redux_pattern/redux/app_state.dart';
import 'package:redux_pattern/redux/reducers.dart';
import 'package:redux_pattern/redux/store.dart';
import 'package:redux_pattern/views/post_screen.dart';

void main() {
  final samplePosts = [
    PostModel(
      id: '1',
      title: 'Redux State Management',
      body: 'Predictable state container for Dart & Flutter',
      author: 'Dan Abramov',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
    ),
    PostModel(
      id: '2',
      title: 'Middleware Async Flow',
      body: 'Intercepting actions for asynchronous work',
      author: 'Andrew Clark',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 2),
    ),
  ];

  Widget buildTestApp(Store<AppState> store) {
    return MaterialApp(
      home: PostScreen(store: store),
    );
  }

  group('Redux PostScreen Widget Tests', () {
    testWidgets('R2: Renders loading indicator when isLoading is true and posts are empty', (tester) async {
      final store = Store<AppState>(
        reducer: appReducer,
        initialState: const AppState(
          isLoading: true,
          posts: [],
          searchQuery: '',
        ),
      );

      await tester.pumpWidget(buildTestApp(store));

      expect(find.byKey(const Key('loading_indicator')), findsOneWidget);
      store.dispose();
    });

    testWidgets('R2: Renders error banner and retry button on error', (tester) async {
      final store = Store<AppState>(
        reducer: appReducer,
        initialState: const AppState(
          isLoading: false,
          posts: [],
          searchQuery: '',
        ),
      );

      await tester.pumpWidget(buildTestApp(store));
      store.dispatch(const FetchPostsFailureAction('Redux Store Error: Backend unavailable'));
      await tester.pump();

      expect(find.byKey(const Key('error_banner')), findsOneWidget);
      expect(find.text('Redux Store Error: Backend unavailable'), findsOneWidget);
      expect(find.byKey(const Key('retry_button')), findsOneWidget);

      // Tap retry button dispatches FetchPostsAction
      await tester.tap(find.byKey(const Key('retry_button')));
      await tester.pump();

      // State is now loading and error is cleared
      expect(store.state.isLoading, isTrue);
      expect(store.state.errorMessage, isNull);

      store.dispose();
    });

    testWidgets('R2: Renders post cards with title, body, author, and favorite icon', (tester) async {
      final store = Store<AppState>(
        reducer: appReducer,
        initialState: AppState(
          isLoading: false,
          posts: samplePosts,
          searchQuery: '',
        ),
      );

      await tester.pumpWidget(buildTestApp(store));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('post_card_1')), findsOneWidget);
      expect(find.text('Redux State Management'), findsOneWidget);
      expect(find.text('Predictable state container for Dart & Flutter'), findsOneWidget);
      expect(find.text('By Dan Abramov'), findsOneWidget);

      expect(find.byKey(const Key('post_card_2')), findsOneWidget);
      expect(find.text('Middleware Async Flow'), findsOneWidget);
      expect(find.text('By Andrew Clark'), findsOneWidget);

      final icon1 = tester.widget<Icon>(find.byKey(const Key('favorite_icon_1')));
      expect(icon1.icon, equals(Icons.favorite_border));

      final icon2 = tester.widget<Icon>(find.byKey(const Key('favorite_icon_2')));
      expect(icon2.icon, equals(Icons.favorite));

      store.dispose();
    });

    testWidgets('R2: Search bar filters visible post list', (tester) async {
      final store = Store<AppState>(
        reducer: appReducer,
        initialState: AppState(
          isLoading: false,
          posts: samplePosts,
          searchQuery: '',
        ),
      );

      await tester.pumpWidget(buildTestApp(store));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('post_card_1')), findsOneWidget);
      expect(find.byKey(const Key('post_card_2')), findsOneWidget);

      // Enter search query
      await tester.enterText(find.byKey(const Key('search_text_field')), 'Middleware');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('post_card_1')), findsNothing);
      expect(find.byKey(const Key('post_card_2')), findsOneWidget);

      // Query with no match
      await tester.enterText(find.byKey(const Key('search_text_field')), 'no_such_post');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('empty_state_text')), findsOneWidget);
      expect(find.text('No posts found'), findsOneWidget);

      store.dispose();
    });

    testWidgets('R2: Tapping favorite button dispatches ToggleFavoriteAction', (tester) async {
      final store = Store<AppState>(
        reducer: appReducer,
        initialState: AppState(
          isLoading: false,
          posts: samplePosts,
          searchQuery: '',
        ),
      );

      await tester.pumpWidget(buildTestApp(store));
      await tester.pumpAndSettle();

      expect(store.state.posts.firstWhere((p) => p.id == '1').isFavorite, isFalse);

      await tester.tap(find.byKey(const Key('favorite_button_1')));
      await tester.pumpAndSettle();

      expect(store.state.posts.firstWhere((p) => p.id == '1').isFavorite, isTrue);
      final iconAfter = tester.widget<Icon>(find.byKey(const Key('favorite_icon_1')));
      expect(iconAfter.icon, equals(Icons.favorite));

      store.dispose();
    });

    testWidgets('R2: Create Post Dialog flow dispatches CreatePostAction', (tester) async {
      final store = Store<AppState>(
        reducer: appReducer,
        initialState: AppState(
          isLoading: false,
          posts: samplePosts,
          searchQuery: '',
        ),
      );

      await tester.pumpWidget(buildTestApp(store));
      await tester.pumpAndSettle();

      // Open Dialog
      await tester.tap(find.byKey(const Key('create_post_fab')));
      await tester.pumpAndSettle();

      expect(find.text('Create New Post'), findsOneWidget);

      // Fill in fields
      await tester.enterText(find.byKey(const Key('create_post_title_field')), 'Widget Test Post');
      await tester.enterText(find.byKey(const Key('create_post_body_field')), 'Widget Test Body');
      await tester.enterText(find.byKey(const Key('create_post_author_field')), 'Redux Dev');

      // Submit
      await tester.tap(find.byKey(const Key('submit_create_button')));
      await tester.pumpAndSettle();

      expect(find.text('Create New Post'), findsNothing);
      expect(store.state.isCreating, isTrue);

      // Simulate reducer receiving success action
      store.dispatch(
        CreatePostSuccessAction(
          PostModel(
            id: 'created_w_1',
            title: 'Widget Test Post',
            body: 'Widget Test Body',
            author: 'Redux Dev',
            createdAt: DateTime.now(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Widget Test Post'), findsOneWidget);
      expect(find.text('By Redux Dev'), findsOneWidget);

      store.dispose();
    });
  });
}
