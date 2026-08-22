import 'package:flutter/foundation.dart';
import '../models/post_model.dart';

/// Controller for managing Post state and business logic in the MVC architecture.
class PostController extends ChangeNotifier {
  final List<PostModel> _posts = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  // Getters
  List<PostModel> get posts => List.unmodifiable(_posts);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get isEmpty => _posts.isEmpty;

  /// Filtered posts matching current search query across title, body, and author.
  List<PostModel> get filteredPosts {
    if (_searchQuery.trim().isEmpty) {
      return List.unmodifiable(_posts);
    }
    final query = _searchQuery.toLowerCase();
    return List.unmodifiable(
      _posts.where((post) {
        return post.title.toLowerCase().contains(query) ||
            post.body.toLowerCase().contains(query) ||
            post.author.toLowerCase().contains(query);
      }),
    );
  }

  /// Initial sample post seed data.
  static List<PostModel> get defaultInitialPosts => [
        PostModel(
          id: 'post_1',
          title: 'Understanding MVC in Flutter',
          body: 'MVC pattern separates business logic in Controller, presentation in View, and domain data in Model.',
          author: 'Alice Johnson',
          isFavorite: true,
          createdAt: DateTime(2026, 1, 15, 10, 30),
          dataSourceOrigin: 'Local Memory',
        ),
        PostModel(
          id: 'post_2',
          title: 'State Management Fundamentals',
          body: 'ChangeNotifier provides an easy way to notify views when controller state changes.',
          author: 'Bob Smith',
          isFavorite: false,
          createdAt: DateTime(2026, 1, 16, 14, 00),
          dataSourceOrigin: 'Local Memory',
        ),
        PostModel(
          id: 'post_3',
          title: 'Declarative UI Best Practices',
          body: 'Flutter widgets rebuild reactively in response to controller notifications.',
          author: 'Charlie Brown',
          isFavorite: false,
          createdAt: DateTime(2026, 1, 17, 9, 15),
          dataSourceOrigin: 'Network API',
        ),
      ];

  /// Loads/fetches posts asynchronously.
  Future<void> fetchPosts({
    bool forceRefresh = false,
    bool simulateError = false,
    List<PostModel>? customPosts,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Async delay for deterministic simulation
    await Future<void>.delayed(const Duration(milliseconds: 10));

    if (simulateError) {
      _isLoading = false;
      _errorMessage = 'Failed to load posts. Please try again.';
      notifyListeners();
      return;
    }

    _posts.clear();
    if (customPosts != null) {
      _posts.addAll(customPosts);
    } else {
      _posts.addAll(defaultInitialPosts);
    }

    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  /// Alias for fetchPosts matching requirement specifications.
  Future<void> loadPosts({
    bool forceRefresh = false,
    bool simulateError = false,
    List<PostModel>? customPosts,
  }) =>
      fetchPosts(
        forceRefresh: forceRefresh,
        simulateError: simulateError,
        customPosts: customPosts,
      );

  /// Retries fetching posts when in error state.
  Future<void> retry() => fetchPosts();

  /// Updates the search filter query and notifies views.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Clears the error message.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Creates a new post and prepends it to the list.
  Future<PostModel> createPost({
    required String title,
    required String body,
    required String author,
    String? dataSourceOrigin,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 5));

    final newPost = PostModel(
      id: 'post_${DateTime.now().millisecondsSinceEpoch}_${_posts.length + 1}',
      title: title,
      body: body,
      author: author,
      isFavorite: false,
      createdAt: DateTime.now(),
      dataSourceOrigin: dataSourceOrigin ?? 'Local Memory',
    );

    _posts.insert(0, newPost);
    _isLoading = false;
    notifyListeners();
    return newPost;
  }

  /// Toggles the favorite status of a post by ID.
  Future<void> toggleFavorite(String id) async {
    final index = _posts.indexWhere((p) => p.id == id);
    if (index == -1) return;

    final currentPost = _posts[index];
    _posts[index] = currentPost.copyWith(isFavorite: !currentPost.isFavorite);
    notifyListeners();
  }

  /// Deletes a post by ID.
  Future<void> deletePost(String id) async {
    _posts.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}
