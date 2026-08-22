import 'package:flutter/foundation.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/usecases/create_post.dart';
import '../../domain/usecases/get_posts.dart';

/// Presentation Controller managing Post UI state via ChangeNotifier
class CleanPostController extends ChangeNotifier {
  final GetPostsUseCase getPostsUseCase;
  final CreatePostUseCase createPostUseCase;
  final PostRepository postRepository;

  List<Post> _allPosts = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  CleanPostController({
    required this.getPostsUseCase,
    required this.createPostUseCase,
    required this.postRepository,
  });

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  List<Post> get allPosts => List.unmodifiable(_allPosts);

  /// Filtered list of posts based on current searchQuery
  List<Post> get posts {
    if (_searchQuery.trim().isEmpty) {
      return List.unmodifiable(_allPosts);
    }
    final q = _searchQuery.toLowerCase();
    return _allPosts.where((p) {
      return p.title.toLowerCase().contains(q) ||
          p.body.toLowerCase().contains(q) ||
          p.author.toLowerCase().contains(q);
    }).toList();
  }

  /// Fetches posts via GetPostsUseCase
  Future<void> fetchPosts({bool forceRefresh = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await getPostsUseCase(forceRefresh: forceRefresh);
      _allPosts = List.from(fetched);
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '').replaceAll('ServerFailure: ', '');
      notifyListeners();
    }
  }

  /// Creates a post via CreatePostUseCase
  Future<Post?> createPost(String title, String body, String author) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await createPostUseCase(title, body, author);
      _allPosts.insert(0, created);
      _isLoading = false;
      notifyListeners();
      return created;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '').replaceAll('ServerFailure: ', '');
      notifyListeners();
      return null;
    }
  }

  /// Toggles favorite status on a post
  Future<void> toggleFavorite(String id) async {
    final index = _allPosts.indexWhere((p) => p.id == id);
    if (index != -1) {
      final current = _allPosts[index];
      final updated = current.copyWith(isFavorite: !current.isFavorite);
      _allPosts[index] = updated;
      notifyListeners();

      try {
        await postRepository.toggleFavorite(id);
      } catch (e) {
        // Rollback on failure
        _allPosts[index] = current;
        notifyListeners();
      }
    }
  }

  /// Deletes a post
  Future<void> deletePost(String id) async {
    final removedIndex = _allPosts.indexWhere((p) => p.id == id);
    if (removedIndex != -1) {
      final removedPost = _allPosts.removeAt(removedIndex);
      notifyListeners();

      try {
        await postRepository.deletePost(id);
      } catch (e) {
        // Rollback on failure
        _allPosts.insert(removedIndex, removedPost);
        notifyListeners();
      }
    }
  }

  /// Updates the in-memory search filter
  void filterPosts(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Clears the search query
  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }
}
