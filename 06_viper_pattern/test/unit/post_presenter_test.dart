import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viper_pattern/entity/post_entity.dart';
import 'package:viper_pattern/interactor/post_interactor.dart';
import 'package:viper_pattern/presenter/post_presenter.dart';
import 'package:viper_pattern/router/post_router.dart';
import 'package:viper_pattern/view/post_view.dart';

class MockViewContract implements PostViewContract {
  bool isLoading = false;
  String? errorMessage;
  List<PostEntity> displayedPosts = [];

  @override
  void showLoading() {
    isLoading = true;
  }

  @override
  void hideLoading() {
    isLoading = false;
  }

  @override
  void showPosts(List<PostEntity> posts) {
    displayedPosts = posts;
  }

  @override
  void showError(String message) {
    errorMessage = message;
  }

  @override
  void hideError() {
    errorMessage = null;
  }
}

class MockInteractorContract implements PostInteractorInputContract {
  bool fetchPostsCalled = false;
  bool forceRefreshParam = false;
  String? createdTitle;
  String? createdBody;
  String? createdAuthor;
  String? toggledId;

  @override
  void fetchPosts({bool forceRefresh = false}) {
    fetchPostsCalled = true;
    forceRefreshParam = forceRefresh;
  }

  @override
  void createPost({
    required String title,
    required String body,
    required String author,
  }) {
    createdTitle = title;
    createdBody = body;
    createdAuthor = author;
  }

  @override
  void toggleFavorite(String postId) {
    toggledId = postId;
  }
}

class MockRouterContract implements PostRouterContract {
  PostEntity? navigatedPost;
  bool showCreateModalCalled = false;

  @override
  void navigateToPostDetail(BuildContext context, PostEntity post) {
    navigatedPost = post;
  }

  @override
  void showCreatePostModal(
    BuildContext context,
    PostPresenterContract presenter,
  ) {
    showCreateModalCalled = true;
  }
}

void main() {
  group('PostPresenter Unit Tests', () {
    late MockViewContract mockView;
    late MockInteractorContract mockInteractor;
    late MockRouterContract mockRouter;
    late PostPresenter presenter;

    final samplePosts = [
      PostEntity(
        id: '1',
        title: 'VIPER Architecture',
        body: 'Clean separation of concerns',
        author: 'Uncle Bob',
        isFavorite: false,
        createdAt: DateTime(2026, 1, 1),
      ),
      PostEntity(
        id: '2',
        title: 'Design Patterns in Flutter',
        body: 'From MVC to VIPER',
        author: 'Martin Fowler',
        isFavorite: true,
        createdAt: DateTime(2026, 1, 2),
      ),
    ];

    setUp(() {
      mockView = MockViewContract();
      mockInteractor = MockInteractorContract();
      mockRouter = MockRouterContract();
      presenter = PostPresenter(
        view: mockView,
        interactor: mockInteractor,
        router: mockRouter,
      );
    });

    test('viewDidLoad shows loading in View and requests posts from Interactor', () {
      presenter.viewDidLoad();

      expect(mockView.isLoading, isTrue);
      expect(mockInteractor.fetchPostsCalled, isTrue);
      expect(mockInteractor.forceRefreshParam, isFalse);
    });

    test('onRefreshRequested triggers fetchPosts with forceRefresh = true', () {
      presenter.onRefreshRequested();

      expect(mockInteractor.fetchPostsCalled, isTrue);
      expect(mockInteractor.forceRefreshParam, isTrue);
    });

    test('onPostsFetched updates view with posts and hides loading/error', () {
      mockView.isLoading = true;
      mockView.errorMessage = 'Old error';

      presenter.onPostsFetched(samplePosts);

      expect(mockView.isLoading, isFalse);
      expect(mockView.errorMessage, isNull);
      expect(mockView.displayedPosts.length, equals(2));
      expect(mockView.displayedPosts.first.title, equals('VIPER Architecture'));
    });

    test('onPostsFetchFailed updates view with error and hides loading', () {
      mockView.isLoading = true;

      presenter.onPostsFetchFailed('Network connection severed');

      expect(mockView.isLoading, isFalse);
      expect(mockView.errorMessage, equals('Network connection severed'));
    });

    test('onSearchQueryChanged filters posts and displays matching subset', () {
      presenter.onPostsFetched(samplePosts);
      expect(mockView.displayedPosts.length, equals(2));

      presenter.onSearchQueryChanged('Fowler');
      expect(mockView.displayedPosts.length, equals(1));
      expect(mockView.displayedPosts.first.author, equals('Martin Fowler'));

      presenter.onSearchQueryChanged('');
      expect(mockView.displayedPosts.length, equals(2));
    });

    test('onFavoriteToggled delegates to Interactor input contract', () {
      presenter.onFavoriteToggled('post_99');
      expect(mockInteractor.toggledId, equals('post_99'));
    });

    test('onCreatePostRequested delegates to Interactor input contract', () {
      presenter.onCreatePostRequested(
        title: 'New VIPER Title',
        body: 'New VIPER Body',
        author: 'VIPER Dev',
      );

      expect(mockInteractor.createdTitle, equals('New VIPER Title'));
      expect(mockInteractor.createdBody, equals('New VIPER Body'));
      expect(mockInteractor.createdAuthor, equals('VIPER Dev'));
    });

    test('onPostCreated adds post and updates view', () {
      presenter.onPostsFetched(samplePosts);

      final newPost = PostEntity(
        id: 'new_3',
        title: 'Created Post',
        body: 'Content',
        author: 'Author',
        createdAt: DateTime(2026, 1, 3),
      );

      presenter.onPostCreated(newPost);

      expect(mockView.displayedPosts.length, equals(3));
      expect(mockView.displayedPosts.first, equals(newPost));
    });

    test('onFavoriteUpdated updates post in internal list and refreshes view', () {
      presenter.onPostsFetched(samplePosts);
      expect(mockView.displayedPosts.first.isFavorite, isFalse);

      final updatedPost = samplePosts.first.copyWith(isFavorite: true);
      presenter.onFavoriteUpdated(updatedPost);

      expect(mockView.displayedPosts.first.isFavorite, isTrue);
      expect(mockView.displayedPosts.first.id, equals('1'));
    });

    test('onRetryTapped hides error, shows loading, and calls fetchPosts(forceRefresh: true)', () {
      mockView.errorMessage = 'Old error';

      presenter.onRetryTapped();

      expect(mockView.errorMessage, isNull);
      expect(mockView.isLoading, isTrue);
      expect(mockInteractor.fetchPostsCalled, isTrue);
      expect(mockInteractor.forceRefreshParam, isTrue);
    });
  });
}
