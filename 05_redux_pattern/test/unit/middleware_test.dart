import 'package:flutter_test/flutter_test.dart';
import 'package:redux_pattern/redux/actions.dart';
import 'package:redux_pattern/redux/app_state.dart';
import 'package:redux_pattern/redux/middleware.dart';
import 'package:redux_pattern/redux/reducers.dart';
import 'package:redux_pattern/redux/store.dart';

class MockReduxPostRepository implements PostRepository {
  List<PostModel> posts = [];
  bool shouldThrow = false;
  String errorMessage = 'Network error';

  @override
  Future<List<PostModel>> getPosts({bool forceRefresh = false}) async {
    await Future<void>.delayed(Duration.zero);
    if (shouldThrow) {
      throw Exception(errorMessage);
    }
    return List<PostModel>.from(posts);
  }

  @override
  Future<PostModel> createPost({
    required String title,
    required String body,
    required String author,
  }) async {
    await Future<void>.delayed(Duration.zero);
    if (shouldThrow) {
      throw Exception(errorMessage);
    }
    final post = PostModel(
      id: 'mock_created_1',
      title: title,
      body: body,
      author: author,
      createdAt: DateTime(2026, 1, 1),
    );
    posts.insert(0, post);
    return post;
  }
}

void main() {
  group('Redux Middleware Unit Tests', () {
    late MockReduxPostRepository mockRepo;
    final samplePosts = [
      PostModel(
        id: '1',
        title: 'Post 1',
        body: 'Body 1',
        author: 'Author 1',
        createdAt: DateTime(2026, 1, 1),
      ),
    ];

    setUp(() {
      mockRepo = MockReduxPostRepository();
      mockRepo.posts = List.from(samplePosts);
    });

    test('Middleware intercepts FetchPostsAction and dispatches FetchPostsSuccessAction on success', () async {
      final dispatchedActions = <dynamic>[];
      final middleware = createPostsMiddleware(repository: mockRepo);

      final store = Store<AppState>(
        reducer: appReducer,
        initialState: AppState.initial(),
        middleware: [
          middleware,
          (s, a, next) {
            dispatchedActions.add(a);
            next(a);
          },
        ],
      );

      store.dispatch(const FetchPostsAction());
      await Future<void>.delayed(Duration.zero);

      expect(store.state.isLoading, isFalse);
      expect(store.state.posts.length, equals(1));
      expect(store.state.posts.first.title, equals('Post 1'));
      expect(dispatchedActions.any((a) => a is FetchPostsSuccessAction), isTrue);
    });

    test('Middleware intercepts FetchPostsAction and dispatches FetchPostsFailureAction on failure', () async {
      mockRepo.shouldThrow = true;
      mockRepo.errorMessage = 'Database offline';

      final store = Store<AppState>(
        reducer: appReducer,
        initialState: AppState.initial(),
        middleware: [createPostsMiddleware(repository: mockRepo)],
      );

      store.dispatch(const FetchPostsAction());
      await Future<void>.delayed(Duration.zero);

      expect(store.state.isLoading, isFalse);
      expect(store.state.errorMessage, equals('Database offline'));
      expect(store.state.posts, isEmpty);
    });

    test('Middleware intercepts CreatePostAction and dispatches CreatePostSuccessAction on success', () async {
      final store = Store<AppState>(
        reducer: appReducer,
        initialState: AppState(posts: samplePosts),
        middleware: [createPostsMiddleware(repository: mockRepo)],
      );

      store.dispatch(
        const CreatePostAction(
          title: 'Created Title',
          body: 'Created Body',
          author: 'Created Author',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(store.state.isCreating, isFalse);
      expect(store.state.posts.length, equals(2));
      expect(store.state.posts.first.title, equals('Created Title'));
    });

    test('Middleware intercepts CreatePostAction and dispatches CreatePostFailureAction on failure', () async {
      mockRepo.shouldThrow = true;
      mockRepo.errorMessage = 'Forbidden action';

      final store = Store<AppState>(
        reducer: appReducer,
        initialState: AppState(posts: samplePosts),
        middleware: [createPostsMiddleware(repository: mockRepo)],
      );

      store.dispatch(
        const CreatePostAction(
          title: 'Invalid Post',
          body: 'Invalid Body',
          author: 'Invalid Author',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(store.state.isCreating, isFalse);
      expect(store.state.errorMessage, equals('Forbidden action'));
    });

    test('Middleware passes unhandled actions directly to next', () {
      var nextCalled = false;
      final middleware = createPostsMiddleware(repository: mockRepo);
      final store = Store<AppState>(
        reducer: appReducer,
        initialState: AppState.initial(),
      );

      middleware(
        store,
        const SearchPostsAction('query'),
        (action) {
          nextCalled = true;
          expect(action, isA<SearchPostsAction>());
        },
      );

      expect(nextCalled, isTrue);
    });
  });
}
