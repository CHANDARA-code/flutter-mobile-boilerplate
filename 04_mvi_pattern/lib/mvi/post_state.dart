import 'package:flutter/foundation.dart';

/// Status of post state machine in MVI pattern.
enum PostStatus {
  initial,
  loading,
  success,
  failure,
}

/// Canonical PostModel representation in MVI pattern.
class PostModel {
  final String id;
  final String title;
  final String body;
  final String author;
  final bool isFavorite;
  final DateTime createdAt;
  final String dataSourceOrigin;

  const PostModel({
    required this.id,
    required this.title,
    required this.body,
    required this.author,
    this.isFavorite = false,
    required this.createdAt,
    this.dataSourceOrigin = 'Local Memory',
  });

  PostModel copyWith({
    String? id,
    String? title,
    String? body,
    String? author,
    bool? isFavorite,
    DateTime? createdAt,
    String? dataSourceOrigin,
  }) {
    return PostModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      author: author ?? this.author,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      dataSourceOrigin: dataSourceOrigin ?? this.dataSourceOrigin,
    );
  }

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      author: json['author'] as String,
      isFavorite: (json['isFavorite'] as bool?) ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      dataSourceOrigin: (json['dataSourceOrigin'] as String?) ?? 'Local Memory',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'author': author,
      'isFavorite': isFavorite,
      'createdAt': createdAt.toIso8601String(),
      'dataSourceOrigin': dataSourceOrigin,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          body == other.body &&
          author == other.author &&
          isFavorite == other.isFavorite &&
          createdAt == other.createdAt &&
          dataSourceOrigin == other.dataSourceOrigin;

  @override
  int get hashCode => Object.hash(
        id,
        title,
        body,
        author,
        isFavorite,
        createdAt,
        dataSourceOrigin,
      );

  @override
  String toString() =>
      'PostModel(id: $id, title: $title, author: $author, isFavorite: $isFavorite, origin: $dataSourceOrigin)';
}

/// Immutable PostState representing the complete UI state in MVI pattern.
@immutable
class PostState {
  final PostStatus status;
  final List<PostModel> posts;
  final String searchQuery;
  final String? errorMessage;
  final bool isCreating;

  const PostState({
    required this.status,
    required this.posts,
    required this.searchQuery,
    this.errorMessage,
    this.isCreating = false,
  });

  /// Factory constructor for the initial unpopulated state.
  const PostState.initial()
      : status = PostStatus.initial,
        posts = const [],
        searchQuery = '',
        errorMessage = null,
        isCreating = false;

  /// Returns filtered posts matching [searchQuery] in title, body, or author.
  List<PostModel> get filteredPosts {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return posts;
    }
    return posts.where((post) {
      return post.title.toLowerCase().contains(query) ||
          post.body.toLowerCase().contains(query) ||
          post.author.toLowerCase().contains(query);
    }).toList();
  }

  /// Creates a copy of [PostState] with updated fields.
  PostState copyWith({
    PostStatus? status,
    List<PostModel>? posts,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
    bool? isCreating,
  }) {
    return PostState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isCreating: isCreating ?? this.isCreating,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostState &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          listEquals(posts, other.posts) &&
          searchQuery == other.searchQuery &&
          errorMessage == other.errorMessage &&
          isCreating == other.isCreating;

  @override
  int get hashCode => Object.hash(
        status,
        Object.hashAll(posts),
        searchQuery,
        errorMessage,
        isCreating,
      );

  @override
  String toString() =>
      'PostState(status: $status, postsCount: ${posts.length}, searchQuery: "$searchQuery", errorMessage: $errorMessage, isCreating: $isCreating)';
}
