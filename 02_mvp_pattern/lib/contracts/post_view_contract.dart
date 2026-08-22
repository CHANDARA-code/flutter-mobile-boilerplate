import '../models/post_model.dart';

/// Pure Dart contract defining the passive view interface for MVP.
abstract class PostViewContract {
  /// Invoked when an asynchronous operation starts.
  void showLoading();

  /// Invoked when an asynchronous operation finishes.
  void hideLoading();

  /// Invoked with the list of posts to display.
  void showPosts(List<PostModel> posts);

  /// Invoked when an error occurs.
  void showError(String message);

  /// Invoked when no posts match the query or the dataset is empty.
  void showEmpty();

  /// Invoked when a new post is successfully created.
  void showPostCreatedSuccess(PostModel post);

  /// Invoked when a post's favorite status is toggled.
  void showFavoriteToggled(PostModel post);

  /// Invoked when a post is deleted.
  void showPostDeleted(String postId);
}
