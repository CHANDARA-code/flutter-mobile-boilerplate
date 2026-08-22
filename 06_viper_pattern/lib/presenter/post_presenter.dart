import 'package:flutter/widgets.dart';
import '../entity/post_entity.dart';
import '../interactor/post_interactor.dart';
import '../router/post_router.dart';
import '../view/post_view.dart';

/// Contract definition for PostPresenter presentation logic.
abstract class PostPresenterContract {
  void viewDidLoad();
  void onRefreshRequested();
  void onSearchQueryChanged(String query);
  void onFavoriteToggled(String postId);
  void onCreatePostRequested({
    required String title,
    required String body,
    required String author,
  });
  void onPostTapped(BuildContext context, PostEntity post);
  void onRetryTapped();
}

/// VIPER Presenter coordinating View, Interactor, and Router.
class PostPresenter implements PostPresenterContract, PostInteractorOutputContract {
  PostViewContract? view;
  final PostInteractorInputContract interactor;
  final PostRouterContract router;

  final List<PostEntity> _allPosts = [];
  String _searchQuery = '';

  PostPresenter({
    this.view,
    required this.interactor,
    required this.router,
  });

  @override
  void viewDidLoad() {
    view?.showLoading();
    interactor.fetchPosts();
  }

  @override
  void onRefreshRequested() {
    interactor.fetchPosts(forceRefresh: true);
  }

  @override
  void onSearchQueryChanged(String query) {
    _searchQuery = query;
    _updateViewWithFilteredPosts();
  }

  @override
  void onFavoriteToggled(String postId) {
    interactor.toggleFavorite(postId);
  }

  @override
  void onCreatePostRequested({
    required String title,
    required String body,
    required String author,
  }) {
    interactor.createPost(title: title, body: body, author: author);
  }

  @override
  void onPostTapped(BuildContext context, PostEntity post) {
    router.navigateToPostDetail(context, post);
  }

  @override
  void onRetryTapped() {
    view?.hideError();
    view?.showLoading();
    interactor.fetchPosts(forceRefresh: true);
  }

  // --- Interactor Output Callbacks ---

  @override
  void onPostsFetched(List<PostEntity> posts) {
    _allPosts
      ..clear()
      ..addAll(posts);
    view?.hideLoading();
    view?.hideError();
    _updateViewWithFilteredPosts();
  }

  @override
  void onPostsFetchFailed(String error) {
    view?.hideLoading();
    view?.showError(error);
  }

  @override
  void onPostCreated(PostEntity post) {
    final exists = _allPosts.any((p) => p.id == post.id);
    if (!exists) {
      _allPosts.insert(0, post);
    }
    view?.hideError();
    _updateViewWithFilteredPosts();
  }

  @override
  void onPostCreateFailed(String error) {
    view?.showError(error);
  }

  @override
  void onFavoriteUpdated(PostEntity updatedPost) {
    final index = _allPosts.indexWhere((p) => p.id == updatedPost.id);
    if (index != -1) {
      _allPosts[index] = updatedPost;
    }
    _updateViewWithFilteredPosts();
  }

  void _updateViewWithFilteredPosts() {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      view?.showPosts(List.unmodifiable(_allPosts));
      return;
    }
    final filtered = _allPosts.where((post) {
      return post.title.toLowerCase().contains(query) ||
          post.body.toLowerCase().contains(query) ||
          post.author.toLowerCase().contains(query);
    }).toList();
    view?.showPosts(List.unmodifiable(filtered));
  }
}
