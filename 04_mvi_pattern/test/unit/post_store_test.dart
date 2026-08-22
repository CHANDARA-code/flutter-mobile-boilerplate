import 'package:flutter_test/flutter_test.dart';
import 'package:mvi_pattern/mvi/post_intent.dart';
import 'package:mvi_pattern/mvi/post_state.dart';
import 'package:mvi_pattern/mvi/post_store.dart';

class MockTestPostRepository implements PostRepository {
  List<PostModel> posts = [];
  bool shouldThrow = false;
  String errorText = 'Repository failure';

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
      throw Exception(errorText);
    }
    final newPost = PostModel(
      id: 'mock_created_${posts.length + 1}',
      title: title,
      body: body,
      author: author,
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: 'Local Memory',
    );
    posts.insert(0, newPost);
    return newPost;
  }
}

void main() {
  group('PostStore Intent Reducer & State Machine Unit Tests', () {
    late MockTestPostRepository mockRepository;
    late PostStore store;

    final initialPosts = [
      PostModel(
        id: '1',
        title: 'MVI Core Concepts',
        body: 'Intents, Model, and View cycle',
        author: 'Author A',
        isFavorite: false,
        createdAt: DateTime(2026, 1, 1),
      ),
      PostModel(
        id: '2',
        title: 'Unidirectional Data Flow',
        body: 'Single source of truth in Flutter',
        author: 'Author B',
        isFavorite: true,
        createdAt: DateTime(2026, 1, 2),
      ),
    ];

    setUp(() {
      mockRepository = MockTestPostRepository();
      mockRepository.posts = List.from(initialPosts);
      store = PostStore(repository: mockRepository);
    });

    tearDown(() {
      store.dispose();
    });

    test('Initial state of PostStore is PostState.initial()', () {
      expect(store.value.status, equals(PostStatus.initial));
      expect(store.value.posts, isEmpty);
      expect(store.value.searchQuery, isEmpty);
      expect(store.value.errorMessage, isNull);
    });

    test('LoadPostsIntent transitions from initial -> loading -> success with posts', () async {
      final emittedStates = <PostState>[];
      store.addListener(() {
        emittedStates.add(store.value);
      });

      await store.processIntent(const LoadPostsIntent());

      expect(emittedStates.length, greaterThanOrEqualTo(2));
      expect(emittedStates.first.status, equals(PostStatus.loading));
      expect(store.value.status, equals(PostStatus.success));
      expect(store.value.posts.length, equals(2));
      expect(store.value.posts[0].id, equals('1'));
      expect(store.value.posts[1].id, equals('2'));
      expect(store.value.errorMessage, isNull);
    });

    test('LoadPostsIntent transitions to failure state when repository throws error', () async {
      mockRepository.shouldThrow = true;
      mockRepository.errorText = 'Server connection failed';

      await store.processIntent(const LoadPostsIntent());

      expect(store.value.status, equals(PostStatus.failure));
      expect(store.value.errorMessage, equals('Server connection failed'));
      expect(store.value.posts, isEmpty);
    });

    test('SearchPostsIntent updates searchQuery deterministically', () async {
      await store.processIntent(const LoadPostsIntent());
      expect(store.value.filteredPosts.length, equals(2));

      await store.processIntent(const SearchPostsIntent('Core'));
      expect(store.value.searchQuery, equals('Core'));
      expect(store.value.filteredPosts.length, equals(1));
      expect(store.value.filteredPosts.first.title, contains('MVI Core'));

      await store.processIntent(const SearchPostsIntent(''));
      expect(store.value.searchQuery, isEmpty);
      expect(store.value.filteredPosts.length, equals(2));
    });

    test('ToggleFavoriteIntent flips favorite state for target post id', () async {
      await store.processIntent(const LoadPostsIntent());
      expect(store.value.posts.firstWhere((p) => p.id == '1').isFavorite, isFalse);

      await store.processIntent(const ToggleFavoriteIntent('1'));
      expect(store.value.posts.firstWhere((p) => p.id == '1').isFavorite, isTrue);

      await store.processIntent(const ToggleFavoriteIntent('1'));
      expect(store.value.posts.firstWhere((p) => p.id == '1').isFavorite, isFalse);
    });

    test('CreatePostIntent creates new post and prepends to list', () async {
      await store.processIntent(const LoadPostsIntent());
      expect(store.value.posts.length, equals(2));

      await store.processIntent(
        const CreatePostIntent(
          title: 'Brand New Post',
          body: 'Content of new post',
          author: 'Newbie',
        ),
      );

      expect(store.value.posts.length, equals(3));
      expect(store.value.posts.first.title, equals('Brand New Post'));
      expect(store.value.posts.first.author, equals('Newbie'));
      expect(store.value.isCreating, isFalse);
    });

    test('CreatePostIntent error handling updates state with error message', () async {
      await store.processIntent(const LoadPostsIntent());
      mockRepository.shouldThrow = true;
      mockRepository.errorText = 'Post creation rejected';

      await store.processIntent(
        const CreatePostIntent(
          title: 'Bad Post',
          body: 'Bad Body',
          author: 'Bad Author',
        ),
      );

      expect(store.value.errorMessage, equals('Post creation rejected'));
      expect(store.value.isCreating, isFalse);
    });

    test('RetryIntent reloads posts and clears previous error', () async {
      mockRepository.shouldThrow = true;
      await store.processIntent(const LoadPostsIntent());
      expect(store.value.status, equals(PostStatus.failure));

      mockRepository.shouldThrow = false;
      await store.processIntent(const RetryIntent());

      expect(store.value.status, equals(PostStatus.success));
      expect(store.value.errorMessage, isNull);
      expect(store.value.posts.length, equals(2));
    });

    test('PostStore.reduce static pure reducer transitions', () {
      const initial = PostState.initial();
      final loading = PostStore.reduce(initial, const LoadPostsIntent());
      expect(loading.status, equals(PostStatus.loading));

      final success = PostStore.reduce(
        loading,
        const LoadPostsIntent(),
        loadedPosts: initialPosts,
      );
      expect(success.status, equals(PostStatus.success));
      expect(success.posts, equals(initialPosts));

      final failure = PostStore.reduce(
        loading,
        const LoadPostsIntent(),
        error: 'Fetch failed',
      );
      expect(failure.status, equals(PostStatus.failure));
      expect(failure.errorMessage, equals('Fetch failed'));
    });
  });
}
