import 'package:flutter/foundation.dart';
import '../models/post_model.dart';
import '../repositories/post_repository.dart';

/// ViewModel managing observable state and repository interactions in MVVM architecture.
class PostViewModel extends ChangeNotifier {
  final PostRepository repository;

  final List<PostModel> _posts = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  PostViewModel({PostRepository? repository})
      : repository = repository ?? PostRepositoryImpl();

  // Observable State Getters
  List<PostModel> get posts => List.unmodifiable(_posts);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get isEmpty => _posts.isEmpty;

  /// Reactive filtered posts matching search query across title, body, and author.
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

  /// Loads posts from the injected repository and notifies listeners.
  Future<void> loadPosts({bool forceRefresh = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await repository.fetchPosts(forceRefresh: forceRefresh);
      _posts.clear();
      _posts.addAll(fetched);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Retries loading posts upon error.
  Future<void> retry() => loadPosts();

  /// Updates the search filter query and notifies UI listeners.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Clears any current error message and notifies listeners.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Creates a new post via the repository and prepends it to the observable list.
  Future<PostModel?> createPost({
    required String title,
    required String body,
    required String author,
    String? dataSourceOrigin,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final newPost = await repository.createPost(
        title: title,
        body: body,
        author: author,
        dataSourceOrigin: dataSourceOrigin,
      );
      _posts.insert(0, newPost);
      _errorMessage = null;
      return newPost;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Toggles favorite status on a post via repository and updates observable state.
  Future<void> toggleFavorite(String id) async {
    try {
      final updated = await repository.toggleFavorite(id);
      final index = _posts.indexWhere((p) => p.id == id);
      if (index != -1) {
        _posts[index] = updated;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  /// Deletes a post via repository and updates observable state.
  Future<void> deletePost(String id) async {
    try {
      await repository.deletePost(id);
      _posts.removeWhere((p) => p.id == id);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }
}
