import '../models/post_model.dart';

/// Abstract repository contract defining data operations for MVVM pattern.
abstract class PostRepository {
  /// Fetches the list of posts.
  Future<List<PostModel>> fetchPosts({bool forceRefresh = false});

  /// Creates and stores a new post.
  Future<PostModel> createPost({
    required String title,
    required String body,
    required String author,
    String? dataSourceOrigin,
  });

  /// Toggles the favorite status of a post by ID.
  Future<PostModel> toggleFavorite(String id);

  /// Deletes a post by ID.
  Future<void> deletePost(String id);
}

/// Concrete implementation of [PostRepository] with simulated latency and storage.
class PostRepositoryImpl implements PostRepository {
  final List<PostModel> _posts = [];
  bool shouldSimulateError = false;
  String simulatedErrorMessage = 'Failed to fetch posts from repository.';

  PostRepositoryImpl({List<PostModel>? initialPosts}) {
    if (initialPosts != null) {
      _posts.addAll(initialPosts);
    } else {
      _seedDefaultPosts();
    }
  }

  void _seedDefaultPosts() {
    _posts.addAll([
      PostModel(
        id: 'mvvm_1',
        title: 'Reactive Architecture with MVVM',
        body: 'MVVM provides separation between UI layout and observable state machine models.',
        author: 'Alice Johnson',
        isFavorite: true,
        createdAt: DateTime(2026, 1, 10, 9, 0),
        dataSourceOrigin: 'Local Memory',
      ),
      PostModel(
        id: 'mvvm_2',
        title: 'Observable State & ListenableBuilder',
        body: 'Flutter 3+ ListenableBuilder enables fine-grained UI rebuilds when ViewModel state changes.',
        author: 'Bob Smith',
        isFavorite: false,
        createdAt: DateTime(2026, 1, 11, 13, 30),
        dataSourceOrigin: 'Local Memory',
      ),
      PostModel(
        id: 'mvvm_3',
        title: 'Repository Pattern & Dependency Inversion',
        body: 'Decoupling ViewModels from concrete data sources allows effortless mocking in unit tests.',
        author: 'Charlie Brown',
        isFavorite: false,
        createdAt: DateTime(2026, 1, 12, 17, 45),
        dataSourceOrigin: 'Network Repository',
      ),
    ]);
  }

  @override
  Future<List<PostModel>> fetchPosts({bool forceRefresh = false}) async {
    await Future<void>.delayed(const Duration(milliseconds: 10));

    if (shouldSimulateError) {
      throw Exception(simulatedErrorMessage);
    }

    return List<PostModel>.unmodifiable(_posts);
  }

  @override
  Future<PostModel> createPost({
    required String title,
    required String body,
    required String author,
    String? dataSourceOrigin,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 5));

    if (shouldSimulateError) {
      throw Exception('Failed to create post in repository.');
    }

    final newPost = PostModel(
      id: 'mvvm_${DateTime.now().millisecondsSinceEpoch}_${_posts.length + 1}',
      title: title,
      body: body,
      author: author,
      isFavorite: false,
      createdAt: DateTime.now(),
      dataSourceOrigin: dataSourceOrigin ?? 'Repository Cache',
    );

    _posts.insert(0, newPost);
    return newPost;
  }

  @override
  Future<PostModel> toggleFavorite(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 5));

    final index = _posts.indexWhere((p) => p.id == id);
    if (index == -1) {
      throw Exception('Post with ID $id not found in repository.');
    }

    final currentPost = _posts[index];
    final updated = currentPost.copyWith(isFavorite: !currentPost.isFavorite);
    _posts[index] = updated;
    return updated;
  }

  @override
  Future<void> deletePost(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 5));

    final initialCount = _posts.length;
    _posts.removeWhere((p) => p.id == id);
    if (_posts.length == initialCount) {
      throw Exception('Post with ID $id not found for deletion.');
    }
  }
}
