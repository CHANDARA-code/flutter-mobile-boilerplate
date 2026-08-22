import 'dart:async';
import '../contracts/post_view_contract.dart';
import '../models/post_model.dart';

/// Pure Dart Presenter in the MVP architecture pattern.
/// Strictly decoupled from Flutter UI and framework libraries.
class PostPresenter {
  PostViewContract? _view;
  final List<PostModel> _allPosts = [];
  String _currentQuery = '';

  /// Attaches the view contract to the presenter.
  void attachView(PostViewContract view) {
    _view = view;
  }

  /// Detaches the view contract to prevent memory leaks and dangling callbacks.
  void detachView() {
    _view = null;
  }

  /// Whether a view is currently attached.
  bool get isViewAttached => _view != null;

  /// Current post list.
  List<PostModel> get allPosts => List.unmodifiable(_allPosts);

  /// Current search query string.
  String get currentQuery => _currentQuery;

  /// Default sample data seeds for MVP pattern.
  static List<PostModel> get defaultInitialPosts => [
        PostModel(
          id: 'mvp_1',
          title: 'Mastering Model-View-Presenter in Flutter',
          body: 'MVP decouples the presentation logic entirely from Flutter widgets via pure Dart contracts.',
          author: 'Alice Johnson',
          isFavorite: true,
          createdAt: DateTime(2026, 1, 10, 8, 30),
          dataSourceOrigin: 'Local Memory',
        ),
        PostModel(
          id: 'mvp_2',
          title: 'Passive View Architecture',
          body: 'The View in MVP is completely passive, delegating all business decisions to the Presenter.',
          author: 'Bob Smith',
          isFavorite: false,
          createdAt: DateTime(2026, 1, 11, 11, 45),
          dataSourceOrigin: 'Local Memory',
        ),
        PostModel(
          id: 'mvp_3',
          title: 'Pure Unit Testing with Mock Contracts',
          body: 'Because the Presenter is pure Dart, tests run in milliseconds without widget pumps.',
          author: 'Charlie Brown',
          isFavorite: false,
          createdAt: DateTime(2026, 1, 12, 16, 20),
          dataSourceOrigin: 'Network API',
        ),
      ];

  /// Loads posts asynchronously and invokes view contract callbacks.
  Future<void> loadPosts({
    bool forceRefresh = false,
    bool simulateError = false,
    List<PostModel>? customPosts,
  }) async {
    _view?.showLoading();

    await Future<void>.delayed(const Duration(milliseconds: 10));

    if (simulateError) {
      _view?.hideLoading();
      _view?.showError('Failed to load posts from server.');
      return;
    }

    _allPosts.clear();
    if (customPosts != null) {
      _allPosts.addAll(customPosts);
    } else {
      _allPosts.addAll(defaultInitialPosts);
    }

    _view?.hideLoading();

    final filtered = _getFilteredPosts();
    if (filtered.isEmpty) {
      _view?.showEmpty();
    } else {
      _view?.showPosts(filtered);
    }
  }

  /// Retries loading posts upon error.
  Future<void> retry() => loadPosts();

  /// Filters posts according to the search query and updates the view.
  void searchPosts(String query) {
    _currentQuery = query;
    final filtered = _getFilteredPosts();
    if (filtered.isEmpty) {
      _view?.showEmpty();
    } else {
      _view?.showPosts(filtered);
    }
  }

  /// Creates a new post and notifies the view.
  Future<PostModel> createPost({
    required String title,
    required String body,
    required String author,
    String? dataSourceOrigin,
  }) async {
    _view?.showLoading();

    await Future<void>.delayed(const Duration(milliseconds: 5));

    final newPost = PostModel(
      id: 'mvp_${DateTime.now().millisecondsSinceEpoch}_${_allPosts.length + 1}',
      title: title,
      body: body,
      author: author,
      isFavorite: false,
      createdAt: DateTime.now(),
      dataSourceOrigin: dataSourceOrigin ?? 'Local Memory',
    );

    _allPosts.insert(0, newPost);
    _view?.hideLoading();
    _view?.showPostCreatedSuccess(newPost);
    _view?.showPosts(_getFilteredPosts());
    return newPost;
  }

  /// Toggles favorite status on a post by ID.
  Future<void> toggleFavorite(String id) async {
    final index = _allPosts.indexWhere((p) => p.id == id);
    if (index == -1) return;

    final currentPost = _allPosts[index];
    final updated = currentPost.copyWith(isFavorite: !currentPost.isFavorite);
    _allPosts[index] = updated;

    _view?.showFavoriteToggled(updated);
    _view?.showPosts(_getFilteredPosts());
  }

  /// Deletes a post by ID.
  Future<void> deletePost(String id) async {
    _allPosts.removeWhere((p) => p.id == id);
    _view?.showPostDeleted(id);

    final remaining = _getFilteredPosts();
    if (remaining.isEmpty) {
      _view?.showEmpty();
    } else {
      _view?.showPosts(remaining);
    }
  }

  List<PostModel> _getFilteredPosts() {
    if (_currentQuery.trim().isEmpty) {
      return List.unmodifiable(_allPosts);
    }
    final query = _currentQuery.toLowerCase();
    return List.unmodifiable(
      _allPosts.where((post) {
        return post.title.toLowerCase().contains(query) ||
            post.body.toLowerCase().contains(query) ||
            post.author.toLowerCase().contains(query);
      }),
    );
  }
}
