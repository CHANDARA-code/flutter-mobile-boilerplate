import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:clean_architecture/core/error/failures.dart';
import 'package:clean_architecture/features/posts/data/datasources/post_local_data_source.dart';
import 'package:clean_architecture/features/posts/data/datasources/post_remote_data_source.dart';
import 'package:clean_architecture/features/posts/data/models/post_model.dart';
import 'package:clean_architecture/features/posts/data/repositories/post_repository_impl.dart';

class MockRemoteDataSource extends Mock implements PostRemoteDataSource {}
class MockLocalDataSource extends Mock implements PostLocalDataSource {}

void main() {
  setUpAll(() {
    registerFallbackValue(PostModel(
      id: 'fallback',
      title: 'fallback',
      body: 'fallback',
      author: 'fallback',
      createdAt: DateTime(2026, 1, 1),
    ));
  });

  late PostRepositoryImpl repository;
  late MockRemoteDataSource mockRemoteDataSource;
  late MockLocalDataSource mockLocalDataSource;

  final tPostModels = [
    PostModel(
      id: '1',
      title: 'Remote Title 1',
      body: 'Remote Body 1',
      author: 'Remote Author',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: 'Remote API',
    ),
    PostModel(
      id: '2',
      title: 'Remote Title 2',
      body: 'Remote Body 2',
      author: 'Remote Author 2',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 2),
      dataSourceOrigin: 'Remote API',
    ),
  ];

  final tLocalPostModels = [
    PostModel(
      id: '1',
      title: 'Local Title 1',
      body: 'Local Body 1',
      author: 'Local Author',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: 'Local Cache',
    ),
  ];

  setUp(() {
    mockRemoteDataSource = MockRemoteDataSource();
    mockLocalDataSource = MockLocalDataSource();
    repository = PostRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
    );
  });

  group('getPosts', () {
    test('should return local cached posts when available and forceRefresh is false', () async {
      when(() => mockLocalDataSource.getLastPosts())
          .thenAnswer((_) async => tLocalPostModels);

      final result = await repository.getPosts(forceRefresh: false);

      expect(result, equals(tLocalPostModels));
      verify(() => mockLocalDataSource.getLastPosts()).called(1);
      verifyZeroInteractions(mockRemoteDataSource);
    });

    test('should fetch from remote and cache locally when local cache is empty', () async {
      when(() => mockLocalDataSource.getLastPosts())
          .thenAnswer((_) async => []);
      when(() => mockRemoteDataSource.fetchPosts())
          .thenAnswer((_) async => tPostModels);
      when(() => mockLocalDataSource.cachePosts(any()))
          .thenAnswer((_) async => {});

      final result = await repository.getPosts(forceRefresh: false);

      expect(result, equals(tPostModels));
      verify(() => mockLocalDataSource.getLastPosts()).called(1);
      verify(() => mockRemoteDataSource.fetchPosts()).called(1);
      verify(() => mockLocalDataSource.cachePosts(tPostModels)).called(1);
    });

    test('should bypass local cache check when forceRefresh is true', () async {
      when(() => mockRemoteDataSource.fetchPosts())
          .thenAnswer((_) async => tPostModels);
      when(() => mockLocalDataSource.cachePosts(any()))
          .thenAnswer((_) async => {});

      final result = await repository.getPosts(forceRefresh: true);

      expect(result, equals(tPostModels));
      verify(() => mockRemoteDataSource.fetchPosts()).called(1);
      verify(() => mockLocalDataSource.cachePosts(tPostModels)).called(1);
    });

    test('should fallback to local cache when remote fetch throws and local cache is available', () async {
      when(() => mockLocalDataSource.getLastPosts())
          .thenAnswer((_) async => tLocalPostModels);
      when(() => mockRemoteDataSource.fetchPosts())
          .thenThrow(Exception('Network timeout'));

      final result = await repository.getPosts(forceRefresh: true);

      expect(result, equals(tLocalPostModels));
      verify(() => mockRemoteDataSource.fetchPosts()).called(1);
      verify(() => mockLocalDataSource.getLastPosts()).called(1);
    });

    test('should throw ServerFailure when remote fails and local cache is empty', () async {
      when(() => mockLocalDataSource.getLastPosts())
          .thenAnswer((_) async => []);
      when(() => mockRemoteDataSource.fetchPosts())
          .thenThrow(Exception('Server unreachable'));

      expect(
        () => repository.getPosts(forceRefresh: true),
        throwsA(isA<ServerFailure>()),
      );
    });
  });

  group('createPost', () {
    test('should create post on remote and save to local cache', () async {
      final tCreated = PostModel(
        id: 'new_1',
        title: 'New Title',
        body: 'New Body',
        author: 'Author',
        createdAt: DateTime(2026, 1, 1),
      );

      when(() => mockRemoteDataSource.createPost('New Title', 'New Body', 'Author'))
          .thenAnswer((_) async => tCreated);
      when(() => mockLocalDataSource.insertPost(any()))
          .thenAnswer((_) async => {});

      final result = await repository.createPost('New Title', 'New Body', 'Author');

      expect(result, equals(tCreated));
      verify(() => mockRemoteDataSource.createPost('New Title', 'New Body', 'Author')).called(1);
      verify(() => mockLocalDataSource.insertPost(tCreated)).called(1);
    });

    test('should fallback to local offline post creation if remote fails', () async {
      when(() => mockRemoteDataSource.createPost('Offline Title', 'Offline Body', 'Author'))
          .thenThrow(Exception('No internet'));
      when(() => mockLocalDataSource.insertPost(any()))
          .thenAnswer((_) async => {});

      final result = await repository.createPost('Offline Title', 'Offline Body', 'Author');

      expect(result.title, equals('Offline Title'));
      expect(result.body, equals('Offline Body'));
      expect(result.author, equals('Author'));
      expect(result.dataSourceOrigin, contains('Offline'));
      verify(() => mockLocalDataSource.insertPost(any())).called(1);
    });
  });

  group('toggleFavorite', () {
    test('should toggle favorite status in local data source', () async {
      final posts = [
        PostModel(
          id: 'post_1',
          title: 'Title',
          body: 'Body',
          author: 'Author',
          isFavorite: false,
          createdAt: DateTime(2026, 1, 1),
        ),
      ];

      when(() => mockLocalDataSource.getLastPosts())
          .thenAnswer((_) async => List.from(posts));
      when(() => mockLocalDataSource.cachePosts(any()))
          .thenAnswer((_) async => {});

      await repository.toggleFavorite('post_1');

      verify(() => mockLocalDataSource.getLastPosts()).called(1);
      verify(() => mockLocalDataSource.cachePosts(any(that: predicate<List<PostModel>>((list) => list.first.isFavorite == true)))).called(1);
    });
  });

  group('deletePost', () {
    test('should delegate deletion to local data source', () async {
      when(() => mockLocalDataSource.deletePost('post_1'))
          .thenAnswer((_) async => {});

      await repository.deletePost('post_1');

      verify(() => mockLocalDataSource.deletePost('post_1')).called(1);
    });
  });
}
