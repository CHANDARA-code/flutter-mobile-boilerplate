import 'package:flutter_test/flutter_test.dart';
import 'package:viper_pattern/entity/post_entity.dart';
import 'package:viper_pattern/interactor/post_interactor.dart';

class MockPresenterCallback implements PostInteractorOutputContract {
  List<PostEntity>? fetchedPosts;
  String? fetchError;
  PostEntity? createdPost;
  String? createError;
  PostEntity? toggledPost;

  @override
  void onPostsFetched(List<PostEntity> posts) {
    fetchedPosts = posts;
  }

  @override
  void onPostsFetchFailed(String error) {
    fetchError = error;
  }

  @override
  void onPostCreated(PostEntity post) {
    createdPost = post;
  }

  @override
  void onPostCreateFailed(String error) {
    createError = error;
  }

  @override
  void onFavoriteUpdated(PostEntity updatedPost) {
    toggledPost = updatedPost;
  }
}

class MockViperDataSource implements PostDataSource {
  List<PostEntity> posts = [];
  bool shouldThrow = false;
  String errorMessage = 'Data Source Error';

  @override
  Future<List<PostEntity>> fetchPosts({bool forceRefresh = false}) async {
    await Future<void>.delayed(Duration.zero);
    if (shouldThrow) {
      throw Exception(errorMessage);
    }
    return List<PostEntity>.from(posts);
  }

  @override
  Future<PostEntity> createPost({
    required String title,
    required String body,
    required String author,
  }) async {
    await Future<void>.delayed(Duration.zero);
    if (shouldThrow) {
      throw Exception(errorMessage);
    }
    final post = PostEntity(
      id: 'created_vip_1',
      title: title,
      body: body,
      author: author,
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
    );
    posts.insert(0, post);
    return post;
  }
}

void main() {
  group('PostInteractor Unit Tests', () {
    late MockViperDataSource mockDataSource;
    late MockPresenterCallback mockPresenter;
    late PostInteractor interactor;

    final initialPosts = [
      PostEntity(
        id: '1',
        title: 'Initial Post 1',
        body: 'Body 1',
        author: 'Author 1',
        isFavorite: false,
        createdAt: DateTime(2026, 1, 1),
      ),
      PostEntity(
        id: '2',
        title: 'Initial Post 2',
        body: 'Body 2',
        author: 'Author 2',
        isFavorite: true,
        createdAt: DateTime(2026, 1, 2),
      ),
    ];

    setUp(() {
      mockDataSource = MockViperDataSource();
      mockDataSource.posts = List.from(initialPosts);
      mockPresenter = MockPresenterCallback();
      interactor = PostInteractor(dataSource: mockDataSource);
      interactor.presenter = mockPresenter;
    });

    test('fetchPosts success triggers onPostsFetched with correct entities', () async {
      await interactor.fetchPosts();

      expect(mockPresenter.fetchedPosts, isNotNull);
      expect(mockPresenter.fetchedPosts!.length, equals(2));
      expect(mockPresenter.fetchedPosts!.first.id, equals('1'));
      expect(mockPresenter.fetchError, isNull);
    });

    test('fetchPosts failure triggers onPostsFetchFailed with error string', () async {
      mockDataSource.shouldThrow = true;
      mockDataSource.errorMessage = 'Network timeout';

      await interactor.fetchPosts();

      expect(mockPresenter.fetchedPosts, isNull);
      expect(mockPresenter.fetchError, equals('Network timeout'));
    });

    test('createPost success triggers onPostCreated callback', () async {
      await interactor.fetchPosts();

      await interactor.createPost(
        title: 'New VIPER Post',
        body: 'VIPER Body',
        author: 'VIPER Author',
      );

      expect(mockPresenter.createdPost, isNotNull);
      expect(mockPresenter.createdPost!.title, equals('New VIPER Post'));
      expect(mockPresenter.createError, isNull);
    });

    test('createPost failure triggers onPostCreateFailed callback', () async {
      mockDataSource.shouldThrow = true;
      mockDataSource.errorMessage = 'Database constraint error';

      await interactor.createPost(
        title: 'Bad Post',
        body: 'Bad Body',
        author: 'Bad Author',
      );

      expect(mockPresenter.createdPost, isNull);
      expect(mockPresenter.createError, equals('Database constraint error'));
    });

    test('toggleFavorite updates internal entity and triggers onFavoriteUpdated', () async {
      await interactor.fetchPosts();

      interactor.toggleFavorite('1');

      expect(mockPresenter.toggledPost, isNotNull);
      expect(mockPresenter.toggledPost!.id, equals('1'));
      expect(mockPresenter.toggledPost!.isFavorite, isTrue);

      interactor.toggleFavorite('1');
      expect(mockPresenter.toggledPost!.isFavorite, isFalse);
    });
  });
}
