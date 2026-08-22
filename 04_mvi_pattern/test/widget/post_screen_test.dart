import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mvi_pattern/mvi/post_intent.dart';
import 'package:mvi_pattern/mvi/post_state.dart';
import 'package:mvi_pattern/mvi/post_store.dart';
import 'package:mvi_pattern/views/post_screen.dart';

class FakeWidgetPostRepository implements PostRepository {
  List<PostModel> posts = [];
  bool shouldThrow = false;
  String errorText = 'Failed to load posts';

  @override
  Future<List<PostModel>> getPosts({bool forceRefresh = false}) async {
    if (shouldThrow) {
      throw Exception(errorText);
    }
    return List<PostModel>.from(posts);
  }

  @override
  Future<PostModel> createPost({
    required String title,
    required String body,
    required String author,
  }) async {
    if (shouldThrow) {
      throw Exception('Create post error');
    }
    final created = PostModel(
      id: 'created_id_99',
      title: title,
      body: body,
      author: author,
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: 'Local Memory',
    );
    posts.insert(0, created);
    return created;
  }
}

void main() {
  final samplePosts = [
    PostModel(
      id: '1',
      title: 'Flutter UI Testing',
      body: 'Testing widgets with WidgetTester and pumpAndSettle',
      author: 'Tester Bob',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
    ),
    PostModel(
      id: '2',
      title: 'MVI Declarative Patterns',
      body: 'State driven UI architecture',
      author: 'Architect Alice',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 2),
    ),
  ];

  Widget buildTestApp(PostStore store) {
    return MaterialApp(
      home: PostScreen(store: store),
    );
  }

  group('PostScreen Widget Tests', () {
    testWidgets('R2: Renders loading spinner when status is loading', (tester) async {
      final fakeRepo = FakeWidgetPostRepository();
      final store = PostStore(
        repository: fakeRepo,
        initialState: const PostState(
          status: PostStatus.loading,
          posts: [],
          searchQuery: '',
        ),
      );

      await tester.pumpWidget(buildTestApp(store));

      expect(find.byKey(const Key('loading_indicator')), findsOneWidget);
    });

    testWidgets('R2: Renders error banner and retry button on failure', (tester) async {
      final fakeRepo = FakeWidgetPostRepository();
      fakeRepo.posts = List.from(samplePosts);
      final store = PostStore(
        repository: fakeRepo,
        initialState: const PostState(
          status: PostStatus.failure,
          posts: [],
          searchQuery: '',
          errorMessage: 'Server is unreachable',
        ),
      );

      await tester.pumpWidget(buildTestApp(store));

      expect(find.byKey(const Key('error_banner')), findsOneWidget);
      expect(find.text('Server is unreachable'), findsOneWidget);
      expect(find.byKey(const Key('retry_button')), findsOneWidget);

      // Tap retry button
      await tester.tap(find.byKey(const Key('retry_button')));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byKey(const Key('error_banner')), findsNothing);
      expect(find.byKey(const Key('post_card_1')), findsOneWidget);
    });

    testWidgets('R2: Renders post cards with title, body, author, and favorite status', (tester) async {
      final fakeRepo = FakeWidgetPostRepository();
      fakeRepo.posts = List.from(samplePosts);
      final store = PostStore(
        repository: fakeRepo,
        initialState: PostState(
          status: PostStatus.success,
          posts: samplePosts,
          searchQuery: '',
        ),
      );

      await tester.pumpWidget(buildTestApp(store));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('post_card_1')), findsOneWidget);
      expect(find.text('Flutter UI Testing'), findsOneWidget);
      expect(find.text('Testing widgets with WidgetTester and pumpAndSettle'), findsOneWidget);
      expect(find.text('By Tester Bob'), findsOneWidget);

      expect(find.byKey(const Key('post_card_2')), findsOneWidget);
      expect(find.text('MVI Declarative Patterns'), findsOneWidget);
      expect(find.text('By Architect Alice'), findsOneWidget);

      // Check favorite icons
      final favIcon1 = tester.widget<Icon>(find.byKey(const Key('favorite_icon_1')));
      expect(favIcon1.icon, equals(Icons.favorite_border));

      final favIcon2 = tester.widget<Icon>(find.byKey(const Key('favorite_icon_2')));
      expect(favIcon2.icon, equals(Icons.favorite));
    });

    testWidgets('R2: Search query filters post list in real time', (tester) async {
      final fakeRepo = FakeWidgetPostRepository();
      fakeRepo.posts = List.from(samplePosts);
      final store = PostStore(
        repository: fakeRepo,
        initialState: PostState(
          status: PostStatus.success,
          posts: samplePosts,
          searchQuery: '',
        ),
      );

      await tester.pumpWidget(buildTestApp(store));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('post_card_1')), findsOneWidget);
      expect(find.byKey(const Key('post_card_2')), findsOneWidget);

      // Enter search query
      await tester.enterText(find.byKey(const Key('search_text_field')), 'Declarative');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('post_card_1')), findsNothing);
      expect(find.byKey(const Key('post_card_2')), findsOneWidget);

      // Search non-existent query
      await tester.enterText(find.byKey(const Key('search_text_field')), 'xyz_not_found');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('empty_state_text')), findsOneWidget);
      expect(find.text('No posts found'), findsOneWidget);
    });

    testWidgets('R2: Tapping favorite button toggles favorite state', (tester) async {
      final fakeRepo = FakeWidgetPostRepository();
      fakeRepo.posts = List.from(samplePosts);
      final store = PostStore(
        repository: fakeRepo,
        initialState: PostState(
          status: PostStatus.success,
          posts: samplePosts,
          searchQuery: '',
        ),
      );

      await tester.pumpWidget(buildTestApp(store));
      await tester.pumpAndSettle();

      final favIconBefore = tester.widget<Icon>(find.byKey(const Key('favorite_icon_1')));
      expect(favIconBefore.icon, equals(Icons.favorite_border));

      // Tap favorite button
      await tester.tap(find.byKey(const Key('favorite_button_1')));
      await tester.pumpAndSettle();

      final favIconAfter = tester.widget<Icon>(find.byKey(const Key('favorite_icon_1')));
      expect(favIconAfter.icon, equals(Icons.favorite));
    });

    testWidgets('R2: FloatingActionButton opens Create Post dialog and creates new post', (tester) async {
      final fakeRepo = FakeWidgetPostRepository();
      fakeRepo.posts = List.from(samplePosts);
      final store = PostStore(
        repository: fakeRepo,
        initialState: PostState(
          status: PostStatus.success,
          posts: samplePosts,
          searchQuery: '',
        ),
      );

      await tester.pumpWidget(buildTestApp(store));
      await tester.pumpAndSettle();

      // Tap FAB
      await tester.tap(find.byKey(const Key('create_post_fab')));
      await tester.pumpAndSettle();

      expect(find.text('Create New Post'), findsOneWidget);
      expect(find.byKey(const Key('create_post_title_field')), findsOneWidget);
      expect(find.byKey(const Key('create_post_body_field')), findsOneWidget);
      expect(find.byKey(const Key('create_post_author_field')), findsOneWidget);

      // Fill in text fields
      await tester.enterText(find.byKey(const Key('create_post_title_field')), 'Integration Test Post');
      await tester.enterText(find.byKey(const Key('create_post_body_field')), 'Detailed test content for MVI');
      await tester.enterText(find.byKey(const Key('create_post_author_field')), 'QA Engineer');

      // Submit
      await tester.tap(find.byKey(const Key('submit_create_button')));
      await tester.pumpAndSettle();

      expect(find.text('Create New Post'), findsNothing);
      expect(find.text('Integration Test Post'), findsOneWidget);
      expect(find.text('By QA Engineer'), findsOneWidget);
    });
  });
}
