import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viper_pattern/entity/post_entity.dart';
import 'package:viper_pattern/interactor/post_interactor.dart';
import 'package:viper_pattern/presenter/post_presenter.dart';
import 'package:viper_pattern/router/post_router.dart';
import 'package:viper_pattern/view/post_view.dart';

class ContractSpyView implements PostViewContract {
  int showLoadingCount = 0;
  int hideLoadingCount = 0;
  int showPostsCount = 0;
  int showErrorCount = 0;
  List<PostEntity>? lastPosts;
  String? lastError;

  @override
  void showLoading() => showLoadingCount++;

  @override
  void hideLoading() => hideLoadingCount++;

  @override
  void showPosts(List<PostEntity> posts) {
    showPostsCount++;
    lastPosts = posts;
  }

  @override
  void showError(String message) {
    showErrorCount++;
    lastError = message;
  }

  @override
  void hideError() {}
}

class ContractSpyInteractor implements PostInteractorInputContract {
  int fetchPostsCount = 0;
  int createPostCount = 0;
  int toggleFavoriteCount = 0;

  @override
  void fetchPosts({bool forceRefresh = false}) => fetchPostsCount++;

  @override
  void createPost({
    required String title,
    required String body,
    required String author,
  }) =>
      createPostCount++;

  @override
  void toggleFavorite(String postId) => toggleFavoriteCount++;
}

class ContractSpyRouter implements PostRouterContract {
  int navigateDetailCount = 0;
  int showModalCount = 0;

  @override
  void navigateToPostDetail(BuildContext context, PostEntity post) {
    navigateDetailCount++;
  }

  @override
  void showCreatePostModal(
    BuildContext context,
    PostPresenterContract presenter,
  ) {
    showModalCount++;
  }
}

void main() {
  group('R3: VIPER Architectural Contract & Separation of Concerns Tests', () {
    test('Presenter Contract Isolation: Presenter interacts strictly via abstract contracts', () {
      final spyView = ContractSpyView();
      final spyInteractor = ContractSpyInteractor();
      final spyRouter = ContractSpyRouter();

      final presenter = PostPresenter(
        view: spyView,
        interactor: spyInteractor,
        router: spyRouter,
      );

      // Presenter lifecycle triggers View & Interactor contracts
      presenter.viewDidLoad();
      expect(spyView.showLoadingCount, equals(1));
      expect(spyInteractor.fetchPostsCount, equals(1));

      // Presenter output callbacks trigger View contract
      presenter.onPostsFetched([
        PostEntity(
          id: 'c1',
          title: 'Contract Post',
          body: 'Contract Body',
          author: 'Auditor',
          createdAt: DateTime(2026, 1, 1),
        ),
      ]);
      expect(spyView.hideLoadingCount, equals(1));
      expect(spyView.showPostsCount, equals(1));
      expect(spyView.lastPosts?.length, equals(1));

      // Presenter error callback triggers View error contract
      presenter.onPostsFetchFailed('VIPER isolation error');
      expect(spyView.showErrorCount, equals(1));
      expect(spyView.lastError, equals('VIPER isolation error'));
    });

    test('Interactor Pure Logic Contract: Interactor interacts solely with DataSource and Output Contract', () async {
      final mockSource = InMemoryPostDataSource();
      final interactor = PostInteractor(dataSource: mockSource);

      var outputReceived = false;
      final mockOutput = _TestOutputCallback((posts) {
        outputReceived = true;
      });
      interactor.presenter = mockOutput;

      await interactor.fetchPosts();
      expect(outputReceived, isTrue);
    });

    test('Module Assembly Contract: PostRouter.createPostModule constructs complete coupled module', () {
      final moduleWidget = PostRouter.createPostModule();
      expect(moduleWidget, isA<PostScreen>());

      final screen = moduleWidget as PostScreen;
      expect(screen.presenter, isA<PostPresenter>());

      final presenter = screen.presenter as PostPresenter;
      expect(presenter.interactor, isA<PostInteractor>());
      expect(presenter.router, isA<PostRouter>());

      final interactor = presenter.interactor as PostInteractor;
      expect(interactor.presenter, equals(presenter));
    });
  });
}

class _TestOutputCallback implements PostInteractorOutputContract {
  final void Function(List<PostEntity> posts) onFetched;

  _TestOutputCallback(this.onFetched);

  @override
  void onPostsFetched(List<PostEntity> posts) => onFetched(posts);

  @override
  void onPostsFetchFailed(String error) {}

  @override
  void onPostCreated(PostEntity post) {}

  @override
  void onPostCreateFailed(String error) {}

  @override
  void onFavoriteUpdated(PostEntity updatedPost) {}
}
