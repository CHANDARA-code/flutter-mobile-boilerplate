import 'package:flutter/foundation.dart';
import '../../models/post_model.dart';
import '../../repositories/post_repository.dart';

/// Presentation ViewModel for Posts using package:provider
class PostViewModel extends ChangeNotifier {
  final PostRepository _repository;

  PostViewModel({required PostRepository repository}) : _repository = repository {
    _isOnline = _repository.isOnline;
  }

  List<PostModel> _allPosts = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  bool _isOnline = true;
  String? _snackbarMessage;

  // Getters for Selectors and Consumers
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get isOnline => _isOnline;
  String? get snackbarMessage => _snackbarMessage;

  List<PostModel> get posts {
    if (_searchQuery.isEmpty) return List.unmodifiable(_allPosts);
    return _allPosts
        .where((p) =>
            p.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            p.body.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            p.author.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  /// Load / Refresh posts
  Future<void> fetchPosts({bool forceRefresh = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allPosts = await _repository.getPosts(forceRefresh: forceRefresh);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search query filter
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Toggle Network Connectivity Simulation (Online vs Offline)
  void setOnlineMode(bool online) {
    _isOnline = online;
    _repository.isOnline = online;
    notifyListeners();
    fetchPosts();
  }

  /// Clear L1 Memory Cache
  void clearMemoryCache() {
    _repository.clearMemoryCache();
    _showToast('L1 Memory Cache cleared. Next fetch reads from Disk or API.');
  }

  /// Toggle Favorite
  Future<void> toggleFavorite(String id) async {
    await _repository.toggleFavorite(id);
    final index = _allPosts.indexWhere((p) => p.id == id);
    if (index != -1) {
      final post = _allPosts[index];
      _allPosts[index] = post.copyWith(isFavorite: !post.isFavorite);
      notifyListeners();
    }
  }

  /// Create a new post
  Future<bool> createPost(String title, String body, String author) async {
    try {
      final newPost = await _repository.createPost(
        title.trim(),
        body.trim(),
        author.trim().isEmpty ? 'Anonymous' : author.trim(),
      );
      _allPosts.insert(0, newPost);
      _showToast('Post created successfully (${newPost.dataSourceOrigin})');
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create post: $e';
      notifyListeners();
      return false;
    }
  }

  /// Delete post
  Future<void> deletePost(String id) async {
    await _repository.deletePost(id);
    _allPosts.removeWhere((p) => p.id == id);
    _showToast('Post removed');
    notifyListeners();
  }

  void _showToast(String message) {
    _snackbarMessage = message;
    notifyListeners();
  }

  void clearSnackbarMessage() {
    _snackbarMessage = null;
  }
}
