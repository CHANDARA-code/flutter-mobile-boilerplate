import 'dart:async';
import 'package:flutter/foundation.dart';
import 'post_intent.dart';
import 'post_state.dart';

/// Contract for fetching and mutating post data.
abstract class PostRepository {
  Future<List<PostModel>> getPosts({bool forceRefresh = false});
  Future<PostModel> createPost({
    required String title,
    required String body,
    required String author,
  });
}

/// In-memory implementation of [PostRepository] with default sample data.
class InMemoryPostRepository implements PostRepository {
  final List<PostModel> _posts = [
    PostModel(
      id: '1',
      title: 'Mastering Flutter Architecture',
      body: 'Explore MVI, Redux, and VIPER patterns for robust mobile apps.',
      author: 'Alice Johnson',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 15, 10, 30),
      dataSourceOrigin: 'Local Memory',
    ),
    PostModel(
      id: '2',
      title: 'State Management Deep Dive',
      body: 'Understanding deterministic state machines and unidirectional data flows.',
      author: 'Bob Smith',
      isFavorite: true,
      createdAt: DateTime(2026, 2, 10, 14, 0),
      dataSourceOrigin: 'Local Memory',
    ),
    PostModel(
      id: '3',
      title: 'Testing Flutter Apps',
      body: 'Comprehensive guide to unit, widget, contract, and integration tests.',
      author: 'Charlie Brown',
      isFavorite: false,
      createdAt: DateTime(2026, 3, 5, 9, 15),
      dataSourceOrigin: 'Local Memory',
    ),
  ];

  bool shouldThrowError = false;
  String errorMessage = 'Failed to load posts from remote server';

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
      throw Exception('Failed to create post');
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

/// PostStore manages MVI state transitions in response to [PostIntent]s.
class PostStore extends ValueNotifier<PostState> {
  final PostRepository _repository;

  PostStore({
    PostRepository? repository,
    PostState initialState = const PostState.initial(),
  })  : _repository = repository ?? InMemoryPostRepository(),
        super(initialState);

  /// Current state getter
  PostState get currentState => value;

  /// Pure reducer function for deterministic state transitions.
  static PostState reduce(
    PostState state,
    PostIntent intent, {
    List<PostModel>? loadedPosts,
    String? error,
    PostModel? createdPost,
  }) {
    if (intent is LoadPostsIntent) {
      if (error != null) {
        return state.copyWith(
          status: PostStatus.failure,
          errorMessage: error,
        );
      }
      if (loadedPosts != null) {
        return state.copyWith(
          status: PostStatus.success,
          posts: loadedPosts,
          clearError: true,
        );
      }
      return state.copyWith(
        status: PostStatus.loading,
        clearError: true,
      );
    } else if (intent is SearchPostsIntent) {
      return state.copyWith(searchQuery: intent.query);
    } else if (intent is ToggleFavoriteIntent) {
      final updatedPosts = state.posts.map((post) {
        if (post.id == intent.postId) {
          return post.copyWith(isFavorite: !post.isFavorite);
        }
        return post;
      }).toList();
      return state.copyWith(posts: updatedPosts);
    } else if (intent is CreatePostIntent) {
      if (createdPost != null) {
        return state.copyWith(
          posts: [createdPost, ...state.posts],
          isCreating: false,
        );
      }
      return state.copyWith(isCreating: true);
    } else if (intent is RetryIntent) {
      return state.copyWith(
        status: PostStatus.loading,
        clearError: true,
      );
    }
    return state;
  }

  /// Processes incoming intents and executes unidirectional state mutations.
  Future<void> processIntent(PostIntent intent) async {
    if (intent is LoadPostsIntent) {
      value = reduce(value, intent);
      try {
        final posts = await _repository.getPosts(forceRefresh: intent.forceRefresh);
        value = reduce(value, intent, loadedPosts: posts);
      } catch (e) {
        value = reduce(value, intent, error: e.toString().replaceAll('Exception: ', ''));
      }
    } else if (intent is SearchPostsIntent) {
      value = reduce(value, intent);
    } else if (intent is ToggleFavoriteIntent) {
      value = reduce(value, intent);
    } else if (intent is CreatePostIntent) {
      value = reduce(value, intent);
      try {
        final created = await _repository.createPost(
          title: intent.title,
          body: intent.body,
          author: intent.author,
        );
        value = reduce(value, intent, createdPost: created);
      } catch (e) {
        value = value.copyWith(
          isCreating: false,
          errorMessage: e.toString().replaceAll('Exception: ', ''),
        );
      }
    } else if (intent is RetryIntent) {
      await processIntent(const LoadPostsIntent(forceRefresh: true));
    }
  }
}
