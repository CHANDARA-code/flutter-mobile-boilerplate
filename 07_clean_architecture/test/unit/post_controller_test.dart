import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:clean_architecture/features/posts/domain/entities/post.dart';
import 'package:clean_architecture/features/posts/domain/repositories/post_repository.dart';
import 'package:clean_architecture/features/posts/domain/usecases/create_post.dart';
import 'package:clean_architecture/features/posts/domain/usecases/get_posts.dart';
import 'package:clean_architecture/features/posts/presentation/controllers/post_controller.dart';
import 'package:clean_architecture/core/error/failures.dart';

class MockGetPostsUseCase extends Mock implements GetPostsUseCase {}
class MockCreatePostUseCase extends Mock implements CreatePostUseCase {}
class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late CleanPostController controller;
  late MockGetPostsUseCase mockGetPostsUseCase;
  late MockCreatePostUseCase mockCreatePostUseCase;
  late MockPostRepository mockPostRepository;

  final tPosts = [
    Post(
      id: '1',
      title: 'Flutter Architecture',
      body: 'State management and clean code',
      author: 'Uncle Bob',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
    ),
    Post(
      id: '2',
      title: 'Dart Patterns',
      body: 'Advanced functional patterns',
      author: 'Martin Fowler',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 2),
    ),
  ];

  setUp(() {
    mockGetPostsUseCase = MockGetPostsUseCase();
    mockCreatePostUseCase = MockCreatePostUseCase();
    mockPostRepository = MockPostRepository();

    controller = CleanPostController(
      getPostsUseCase: mockGetPostsUseCase,
      createPostUseCase: mockCreatePostUseCase,
      postRepository: mockPostRepository,
    );
  });

  group('CleanPostController', () {
    test('initial state is correct', () {
      expect(controller.posts, isEmpty);
      expect(controller.allPosts, isEmpty);
      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
      expect(controller.searchQuery, isEmpty);
    });

    test('fetchPosts success updates state and notifies listeners', () async {
      when(() => mockGetPostsUseCase(forceRefresh: false))
          .thenAnswer((_) async => tPosts);

      int listenerNotificationCount = 0;
      controller.addListener(() => listenerNotificationCount++);

      final future = controller.fetchPosts();
      expect(controller.isLoading, isTrue);

      await future;

      expect(controller.isLoading, isFalse);
      expect(controller.posts, equals(tPosts));
      expect(controller.errorMessage, isNull);
      expect(listenerNotificationCount, greaterThan(0));
    });

    test('fetchPosts failure sets errorMessage and resets loading', () async {
      when(() => mockGetPostsUseCase(forceRefresh: true))
          .thenThrow(const ServerFailure('Network failure 503'));

      await controller.fetchPosts(forceRefresh: true);

      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, contains('Network failure 503'));
      expect(controller.posts, isEmpty);
    });

    test('createPost adds new post to front of list', () async {
      final newPost = Post(
        id: '99',
        title: 'New Title',
        body: 'New Body',
        author: 'Author',
        createdAt: DateTime(2026, 1, 1),
      );

      when(() => mockCreatePostUseCase('New Title', 'New Body', 'Author'))
          .thenAnswer((_) async => newPost);

      final result = await controller.createPost('New Title', 'New Body', 'Author');

      expect(result, equals(newPost));
      expect(controller.posts.first, equals(newPost));
      expect(controller.isLoading, isFalse);
    });

    test('toggleFavorite toggles favorite status optimistically and calls repository', () async {
      when(() => mockGetPostsUseCase(forceRefresh: false))
          .thenAnswer((_) async => List.from(tPosts));
      when(() => mockPostRepository.toggleFavorite('1'))
          .thenAnswer((_) async => {});

      await controller.fetchPosts();
      expect(controller.posts.first.isFavorite, isFalse);

      await controller.toggleFavorite('1');
      expect(controller.posts.first.isFavorite, isTrue);
      verify(() => mockPostRepository.toggleFavorite('1')).called(1);
    });

    test('deletePost removes post from state and calls repository', () async {
      when(() => mockGetPostsUseCase(forceRefresh: false))
          .thenAnswer((_) async => List.from(tPosts));
      when(() => mockPostRepository.deletePost('1'))
          .thenAnswer((_) async => {});

      await controller.fetchPosts();
      expect(controller.posts.length, equals(2));

      await controller.deletePost('1');
      expect(controller.posts.length, equals(1));
      expect(controller.posts.any((p) => p.id == '1'), isFalse);
      verify(() => mockPostRepository.deletePost('1')).called(1);
    });

    test('filterPosts filters posts in memory by query', () async {
      when(() => mockGetPostsUseCase(forceRefresh: false))
          .thenAnswer((_) async => List.from(tPosts));

      await controller.fetchPosts();
      expect(controller.posts.length, equals(2));

      controller.filterPosts('Dart');
      expect(controller.posts.length, equals(1));
      expect(controller.posts.first.title, equals('Dart Patterns'));

      controller.filterPosts('Fowler');
      expect(controller.posts.length, equals(1));
      expect(controller.posts.first.author, equals('Martin Fowler'));

      controller.clearSearch();
      expect(controller.posts.length, equals(2));
    });
  });
}
