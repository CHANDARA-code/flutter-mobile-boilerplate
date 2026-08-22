import 'package:flutter/foundation.dart';
import 'app_state.dart';

/// Action to trigger fetching posts.
class FetchPostsAction {
  final bool forceRefresh;

  const FetchPostsAction({this.forceRefresh = false});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FetchPostsAction &&
          runtimeType == other.runtimeType &&
          forceRefresh == other.forceRefresh;

  @override
  int get hashCode => forceRefresh.hashCode;

  @override
  String toString() => 'FetchPostsAction(forceRefresh: $forceRefresh)';
}

/// Action dispatched when posts are successfully fetched.
class FetchPostsSuccessAction {
  final List<PostModel> posts;

  const FetchPostsSuccessAction(this.posts);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FetchPostsSuccessAction &&
          runtimeType == other.runtimeType &&
          listEquals(posts, other.posts);

  @override
  int get hashCode => Object.hashAll(posts);

  @override
  String toString() => 'FetchPostsSuccessAction(postsCount: ${posts.length})';
}

/// Action dispatched when fetching posts fails.
class FetchPostsFailureAction {
  final String error;

  const FetchPostsFailureAction(this.error);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FetchPostsFailureAction &&
          runtimeType == other.runtimeType &&
          error == other.error;

  @override
  int get hashCode => error.hashCode;

  @override
  String toString() => 'FetchPostsFailureAction(error: "$error")';
}

/// Action dispatched to filter posts by search query.
class SearchPostsAction {
  final String query;

  const SearchPostsAction(this.query);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchPostsAction &&
          runtimeType == other.runtimeType &&
          query == other.query;

  @override
  int get hashCode => query.hashCode;

  @override
  String toString() => 'SearchPostsAction(query: "$query")';
}

/// Action dispatched to toggle favorite status of a post.
class ToggleFavoriteAction {
  final String postId;

  const ToggleFavoriteAction(this.postId);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ToggleFavoriteAction &&
          runtimeType == other.runtimeType &&
          postId == other.postId;

  @override
  int get hashCode => postId.hashCode;

  @override
  String toString() => 'ToggleFavoriteAction(postId: "$postId")';
}

/// Action dispatched to create a new post.
class CreatePostAction {
  final String title;
  final String body;
  final String author;

  const CreatePostAction({
    required this.title,
    required this.body,
    required this.author,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreatePostAction &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          body == other.body &&
          author == other.author;

  @override
  int get hashCode => Object.hash(title, body, author);

  @override
  String toString() =>
      'CreatePostAction(title: "$title", body: "$body", author: "$author")';
}

/// Action dispatched when a post is successfully created.
class CreatePostSuccessAction {
  final PostModel post;

  const CreatePostSuccessAction(this.post);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreatePostSuccessAction &&
          runtimeType == other.runtimeType &&
          post == other.post;

  @override
  int get hashCode => post.hashCode;

  @override
  String toString() => 'CreatePostSuccessAction(post: ${post.id})';
}

/// Action dispatched when creating a post fails.
class CreatePostFailureAction {
  final String error;

  const CreatePostFailureAction(this.error);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreatePostFailureAction &&
          runtimeType == other.runtimeType &&
          error == other.error;

  @override
  int get hashCode => error.hashCode;

  @override
  String toString() => 'CreatePostFailureAction(error: "$error")';
}

/// Action to clear the current error message.
class ClearErrorAction {
  const ClearErrorAction();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClearErrorAction && runtimeType == other.runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'ClearErrorAction()';
}
