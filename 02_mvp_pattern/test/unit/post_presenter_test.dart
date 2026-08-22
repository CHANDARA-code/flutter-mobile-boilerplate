import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_pattern/contracts/post_view_contract.dart';
import 'package:mvp_pattern/models/post_model.dart';
import 'package:mvp_pattern/presenters/post_presenter.dart';

/// Spy/Mock implementation of PostViewContract to verify Presenter contract calls.
class MockPostViewContract implements PostViewContract {
  bool isLoadingShown = false;
  bool isLoadingHidden = false;
  List<PostModel>? displayedPosts;
  String? errorMessage;
  bool isEmptyShown = false;
  PostModel? createdPost;
  PostModel? favoritedPost;
  String? deletedPostId;

  final List<String> callOrder = [];

  void reset() {
    isLoadingShown = false;
    isLoadingHidden = false;
    displayedPosts = null;
    errorMessage = null;
    isEmptyShown = false;
    createdPost = null;
    favoritedPost = null;
    deletedPostId = null;
    callOrder.clear();
  }

  @override
  void showLoading() {
    isLoadingShown = true;
    callOrder.add('showLoading');
  }

  @override
  void hideLoading() {
    isLoadingHidden = true;
    callOrder.add('hideLoading');
  }

  @override
  void showPosts(List<PostModel> posts) {
    displayedPosts = posts;
    callOrder.add('showPosts');
  }

  @override
  void showError(String message) {
    errorMessage = message;
    callOrder.add('showError');
  }

  @override
  void showEmpty() {
    isEmptyShown = true;
    callOrder.add('showEmpty');
  }

  @override
  void showPostCreatedSuccess(PostModel post) {
    createdPost = post;
    callOrder.add('showPostCreatedSuccess');
  }

  @override
  void showFavoriteToggled(PostModel post) {
    favoritedPost = post;
    callOrder.add('showFavoriteToggled');
  }

  @override
  void showPostDeleted(String postId) {
    deletedPostId = postId;
    callOrder.add('showPostDeleted');
  }
}

void main() {
  group('PostPresenter Unit Tests with Mock Contract (R1)', () {
    late PostPresenter presenter;
    late MockPostViewContract mockView;

    setUp(() {
      presenter = PostPresenter();
      mockView = MockPostViewContract();
      presenter.attachView(mockView);
    });

    tearDown(() {
      presenter.detachView();
    });

    test('attachView and detachView manage view lifecycle correctly', () {
      expect(presenter.isViewAttached, isTrue);

      presenter.detachView();
      expect(presenter.isViewAttached, isFalse);

      presenter.attachView(mockView);
      expect(presenter.isViewAttached, isTrue);
    });

    test('loadPosts() executes showLoading -> hideLoading -> showPosts in order', () async {
      await presenter.loadPosts();

      expect(mockView.isLoadingShown, isTrue);
      expect(mockView.isLoadingHidden, isTrue);
      expect(mockView.displayedPosts, isNotNull);
      expect(mockView.displayedPosts!.length, equals(PostPresenter.defaultInitialPosts.length));
      expect(mockView.errorMessage, isNull);

      // Verify strict contract call sequence
      expect(mockView.callOrder, ['showLoading', 'hideLoading', 'showPosts']);
    });

    test('loadPosts(customPosts: []) calls showEmpty when dataset is empty', () async {
      await presenter.loadPosts(customPosts: []);

      expect(mockView.isLoadingShown, isTrue);
      expect(mockView.isLoadingHidden, isTrue);
      expect(mockView.isEmptyShown, isTrue);
      expect(mockView.callOrder, ['showLoading', 'hideLoading', 'showEmpty']);
    });

    test('loadPosts(simulateError: true) triggers showError and stops without showPosts', () async {
      await presenter.loadPosts(simulateError: true);

      expect(mockView.isLoadingShown, isTrue);
      expect(mockView.isLoadingHidden, isTrue);
      expect(mockView.errorMessage, 'Failed to load posts from server.');
      expect(mockView.displayedPosts, isNull);
      expect(mockView.callOrder, ['showLoading', 'hideLoading', 'showError']);
    });

    test('retry() re-invokes loadPosts() successfully', () async {
      await presenter.loadPosts(simulateError: true);
      expect(mockView.errorMessage, isNotNull);

      mockView.reset();
      await presenter.retry();

      expect(mockView.displayedPosts, isNotNull);
      expect(mockView.errorMessage, isNull);
    });

    test('searchPosts() filters posts and invokes showPosts or showEmpty', () async {
      await presenter.loadPosts();
      mockView.reset();

      // Search matching post
      presenter.searchPosts('Passive');
      expect(mockView.displayedPosts, isNotNull);
      expect(mockView.displayedPosts!.length, 1);
      expect(mockView.displayedPosts!.first.title, contains('Passive View'));
      expect(mockView.callOrder, ['showPosts']);

      // Search matching author
      mockView.reset();
      presenter.searchPosts('Charlie');
      expect(mockView.displayedPosts!.length, 1);
      expect(mockView.displayedPosts!.first.author, 'Charlie Brown');

      // Search non-matching query
      mockView.reset();
      presenter.searchPosts('non_existent_search_query_123');
      expect(mockView.isEmptyShown, isTrue);
      expect(mockView.callOrder, ['showEmpty']);

      // Clear search
      mockView.reset();
      presenter.searchPosts('');
      expect(mockView.displayedPosts!.length, equals(PostPresenter.defaultInitialPosts.length));
    });

    test('createPost() invokes showLoading -> hideLoading -> showPostCreatedSuccess -> showPosts', () async {
      await presenter.loadPosts();
      mockView.reset();

      final newPost = await presenter.createPost(
        title: 'New MVP Article',
        body: 'Testing creation flow',
        author: 'Contract Specialist',
        dataSourceOrigin: 'Memory',
      );

      expect(mockView.createdPost, equals(newPost));
      expect(mockView.displayedPosts!.first, equals(newPost));
      expect(mockView.callOrder, [
        'showLoading',
        'hideLoading',
        'showPostCreatedSuccess',
        'showPosts',
      ]);
    });

    test('toggleFavorite() updates post and invokes showFavoriteToggled -> showPosts', () async {
      await presenter.loadPosts();
      final target = presenter.allPosts[1]; // Initially isFavorite = false
      mockView.reset();

      await presenter.toggleFavorite(target.id);

      expect(mockView.favoritedPost, isNotNull);
      expect(mockView.favoritedPost!.id, target.id);
      expect(mockView.favoritedPost!.isFavorite, isTrue);
      expect(mockView.callOrder, ['showFavoriteToggled', 'showPosts']);
    });

    test('deletePost() removes post and invokes showPostDeleted -> showPosts', () async {
      await presenter.loadPosts();
      final targetId = presenter.allPosts.first.id;
      final initialCount = presenter.allPosts.length;
      mockView.reset();

      await presenter.deletePost(targetId);

      expect(mockView.deletedPostId, targetId);
      expect(mockView.displayedPosts!.length, initialCount - 1);
      expect(mockView.callOrder, ['showPostDeleted', 'showPosts']);
    });

    test('no contract calls occur if view is detached', () async {
      presenter.detachView();
      mockView.reset();

      await presenter.loadPosts();
      expect(mockView.callOrder, isEmpty);

      presenter.searchPosts('test');
      expect(mockView.callOrder, isEmpty);

      await presenter.createPost(title: 'T', body: 'B', author: 'A');
      expect(mockView.callOrder, isEmpty);
    });
  });
}
