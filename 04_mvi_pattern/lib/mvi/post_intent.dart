/// Sealed base class representing all user intents in MVI architecture.
abstract class PostIntent {
  const PostIntent();
}

/// Intent to load posts from data source.
class LoadPostsIntent extends PostIntent {
  final bool forceRefresh;

  const LoadPostsIntent({this.forceRefresh = false});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoadPostsIntent &&
          runtimeType == other.runtimeType &&
          forceRefresh == other.forceRefresh;

  @override
  int get hashCode => forceRefresh.hashCode;

  @override
  String toString() => 'LoadPostsIntent(forceRefresh: $forceRefresh)';
}

/// Intent to filter posts by a search query string.
class SearchPostsIntent extends PostIntent {
  final String query;

  const SearchPostsIntent(this.query);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchPostsIntent &&
          runtimeType == other.runtimeType &&
          query == other.query;

  @override
  int get hashCode => query.hashCode;

  @override
  String toString() => 'SearchPostsIntent(query: "$query")';
}

/// Intent to toggle the favorite status of a specific post.
class ToggleFavoriteIntent extends PostIntent {
  final String postId;

  const ToggleFavoriteIntent(this.postId);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ToggleFavoriteIntent &&
          runtimeType == other.runtimeType &&
          postId == other.postId;

  @override
  int get hashCode => postId.hashCode;

  @override
  String toString() => 'ToggleFavoriteIntent(postId: "$postId")';
}

/// Intent to create a new post with given title, body, and author.
class CreatePostIntent extends PostIntent {
  final String title;
  final String body;
  final String author;

  const CreatePostIntent({
    required this.title,
    required this.body,
    required this.author,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreatePostIntent &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          body == other.body &&
          author == other.author;

  @override
  int get hashCode => Object.hash(title, body, author);

  @override
  String toString() =>
      'CreatePostIntent(title: "$title", body: "$body", author: "$author")';
}

/// Intent to retry failed post loading.
class RetryIntent extends PostIntent {
  const RetryIntent();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RetryIntent && runtimeType == other.runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'RetryIntent()';
}
