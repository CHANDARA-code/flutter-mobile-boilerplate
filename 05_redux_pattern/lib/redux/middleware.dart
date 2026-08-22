import 'dart:async';
import 'actions.dart';
import 'app_state.dart';
import 'store.dart';

/// Contract for asynchronous post operations in Redux architecture.
abstract class PostRepository {
  Future<List<PostModel>> getPosts({bool forceRefresh = false});
  Future<PostModel> createPost({
    required String title,
    required String body,
    required String author,
  });
}

/// In-memory implementation of [PostRepository] with default sample posts.
class InMemoryPostRepository implements PostRepository {
  final List<PostModel> _posts = [
    PostModel(
      id: '1',
      title: 'Redux Architecture in Flutter',
      body: 'Single source of truth with pure reducers and middleware.',
      author: 'Dan Abramov',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 10, 10, 0),
      dataSourceOrigin: 'Local Memory',
    ),
    PostModel(
      id: '2',
      title: 'Handling Async Side-Effects',
      body: 'Keep reducers 100% synchronous while middleware handles API calls.',
      author: 'Andrew Clark',
      isFavorite: true,
      createdAt: DateTime(2026, 2, 5, 15, 30),
      dataSourceOrigin: 'Local Memory',
    ),
    PostModel(
      id: '3',
      title: 'Redux State Immutability',
      body: 'Ensuring predictable state mutations and time-travel debugging.',
      author: 'Sophie Alpert',
      isFavorite: false,
      createdAt: DateTime(2026, 3, 1, 12, 0),
      dataSourceOrigin: 'Local Memory',
    ),
  ];

  bool shouldThrowError = false;
  String errorMessage = 'Server unreachable: Redux fetch error';

  @override
  Future<List<PostModel>> getPosts({bool forceRefresh = false}) async {
    await Future<void>.delayed(Duration.zero);
    if (shouldThrowError) {
      throw Exception(errorMessage);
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
    if (shouldThrowError) {
      throw Exception('Failed to create post via Redux middleware');
    }
    final newPost = PostModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      body: body,
      author: author,
      isFavorite: false,
      createdAt: DateTime.now(),
      dataSourceOrigin: 'Local Memory',
    );
    _posts.insert(0, newPost);
    return newPost;
  }
}

/// Factory that creates the Redux middleware handling async side-effects.
Middleware<AppState> createPostsMiddleware({PostRepository? repository}) {
  final repo = repository ?? InMemoryPostRepository();

  return (Store<AppState> store, dynamic action, NextDispatcher next) async {
    next(action);

    if (action is FetchPostsAction) {
      try {
        final posts = await repo.getPosts(forceRefresh: action.forceRefresh);
        store.dispatch(FetchPostsSuccessAction(posts));
      } catch (e) {
        store.dispatch(
          FetchPostsFailureAction(
            e.toString().replaceAll('Exception: ', ''),
          ),
        );
      }
    } else if (action is CreatePostAction) {
      try {
        final post = await repo.createPost(
          title: action.title,
          body: action.body,
          author: action.author,
        );
        store.dispatch(CreatePostSuccessAction(post));
      } catch (e) {
        store.dispatch(
          CreatePostFailureAction(
            e.toString().replaceAll('Exception: ', ''),
          ),
        );
      }
    }
  };
}
