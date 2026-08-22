import 'actions.dart';
import 'app_state.dart';

/// Pure reducer function for Redux architecture.
///
/// Guaranteed to have zero asynchronous side-effects, zero mutations of
/// incoming objects, and 100% deterministic outputs.
AppState appReducer(AppState state, dynamic action) {
  if (action is FetchPostsAction) {
    return state.copyWith(
      isLoading: true,
      clearError: true,
    );
  } else if (action is FetchPostsSuccessAction) {
    return state.copyWith(
      isLoading: false,
      posts: action.posts,
      clearError: true,
    );
  } else if (action is FetchPostsFailureAction) {
    return state.copyWith(
      isLoading: false,
      errorMessage: action.error,
    );
  } else if (action is SearchPostsAction) {
    return state.copyWith(
      searchQuery: action.query,
    );
  } else if (action is ToggleFavoriteAction) {
    final updatedPosts = state.posts.map((post) {
      if (post.id == action.postId) {
        return post.copyWith(isFavorite: !post.isFavorite);
      }
      return post;
    }).toList();
    return state.copyWith(posts: updatedPosts);
  } else if (action is CreatePostAction) {
    return state.copyWith(
      isCreating: true,
    );
  } else if (action is CreatePostSuccessAction) {
    return state.copyWith(
      isCreating: false,
      posts: [action.post, ...state.posts],
      clearError: true,
    );
  } else if (action is CreatePostFailureAction) {
    return state.copyWith(
      isCreating: false,
      errorMessage: action.error,
    );
  } else if (action is ClearErrorAction) {
    return state.copyWith(
      clearError: true,
    );
  }

  return state;
}
