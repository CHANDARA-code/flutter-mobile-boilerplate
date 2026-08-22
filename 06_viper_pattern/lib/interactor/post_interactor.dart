import 'dart:async';
import '../entity/post_entity.dart';

/// Contract for Interactor output callbacks to the Presenter.
abstract class PostInteractorOutputContract {
  void onPostsFetched(List<PostEntity> posts);
  void onPostsFetchFailed(String error);
  void onPostCreated(PostEntity post);
  void onPostCreateFailed(String error);
  void onFavoriteUpdated(PostEntity updatedPost);
}

/// Contract for incoming operations to the Interactor from Presenter.
abstract class PostInteractorInputContract {
  void fetchPosts({bool forceRefresh = false});
  void createPost({
    required String title,
    required String body,
    required String author,
  });
  void toggleFavorite(String postId);
}

/// Data source contract for retrieving and persisting post entities.
abstract class PostDataSource {
  Future<List<PostEntity>> fetchPosts({bool forceRefresh = false});
  Future<PostEntity> createPost({
    required String title,
    required String body,
    required String author,
  });
}

/// In-memory implementation of [PostDataSource] with initial data.
class InMemoryPostDataSource implements PostDataSource {
  final List<PostEntity> _posts = [
    PostEntity(
      id: '1',
      title: 'VIPER Architecture in Flutter',
      body: 'Clean separation between View, Interactor, Presenter, Entity, and Router.',
      author: 'Clean Architect',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 15, 10, 0),
      dataSourceOrigin: 'Local Memory',
    ),
    PostEntity(
      id: '2',
      title: 'Single Responsibility & Wireframing',
      body: 'Decoupled routing and boundary contracts for massive scale.',
      author: 'VIPER Expert',
      isFavorite: true,
      createdAt: DateTime(2026, 2, 1, 14, 30),
      dataSourceOrigin: 'Local Memory',
    ),
    PostEntity(
      id: '3',
      title: 'Testing VIPER Modules',
      body: 'Unit testing presenters with mock contracts without UI frameworks.',
      author: 'Test Master',
      isFavorite: false,
      createdAt: DateTime(2026, 3, 10, 9, 0),
      dataSourceOrigin: 'Local Memory',
    ),
  ];

  bool shouldThrow = false;
  String errorMessage = 'Failed to fetch posts from VIPER data source';

  @override
  Future<List<PostEntity>> fetchPosts({bool forceRefresh = false}) async {
    await Future<void>.delayed(Duration.zero);
    if (shouldThrow) {
      throw Exception(errorMessage);
    }
    return List<PostEntity>.from(_posts);
  }

  @override
  Future<PostEntity> createPost({
    required String title,
    required String body,
    required String author,
  }) async {
    await Future<void>.delayed(Duration.zero);
    if (shouldThrow) {
      throw Exception('Failed to create post in VIPER data source');
    }
    final created = PostEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      body: body,
      author: author,
      isFavorite: false,
      createdAt: DateTime.now(),
      dataSourceOrigin: 'Local Memory',
    );
    _posts.insert(0, created);
    return created;
  }
}

/// VIPER Interactor executing business logic and data source orchestration.
class PostInteractor implements PostInteractorInputContract {
  PostInteractorOutputContract? presenter;
  final PostDataSource dataSource;
  final List<PostEntity> _posts = [];

  PostInteractor({
    PostDataSource? dataSource,
  }) : dataSource = dataSource ?? InMemoryPostDataSource();

  @override
  Future<void> fetchPosts({bool forceRefresh = false}) async {
    try {
      final posts = await dataSource.fetchPosts(forceRefresh: forceRefresh);
      _posts
        ..clear()
        ..addAll(posts);
      presenter?.onPostsFetched(List.unmodifiable(_posts));
    } catch (e) {
      presenter?.onPostsFetchFailed(
        e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  @override
  Future<void> createPost({
    required String title,
    required String body,
    required String author,
  }) async {
    try {
      final created = await dataSource.createPost(
        title: title,
        body: body,
        author: author,
      );
      _posts.insert(0, created);
      presenter?.onPostCreated(created);
    } catch (e) {
      presenter?.onPostCreateFailed(
        e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  @override
  void toggleFavorite(String postId) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final current = _posts[index];
      final updated = current.copyWith(isFavorite: !current.isFavorite);
      _posts[index] = updated;
      presenter?.onFavoriteUpdated(updated);
    }
  }
}
