import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:clean_architecture/features/posts/domain/entities/post.dart';
import 'package:clean_architecture/features/posts/domain/repositories/post_repository.dart';
import 'package:clean_architecture/features/posts/domain/usecases/get_posts.dart';
import 'package:clean_architecture/core/error/failures.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late GetPostsUseCase useCase;
  late MockPostRepository mockRepository;

  final tPosts = [
    Post(
      id: '1',
      title: 'Clean Architecture Test',
      body: 'Testing use case execution',
      author: 'Test Author',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: 'Test Origin',
    ),
    Post(
      id: '2',
      title: 'Second Test Post',
      body: 'Another testing post body',
      author: 'Tester Two',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 2),
      dataSourceOrigin: 'Test Origin',
    ),
  ];

  setUp(() {
    mockRepository = MockPostRepository();
    useCase = GetPostsUseCase(mockRepository);
  });

  group('GetPostsUseCase', () {
    test('should get list of posts from the repository when forceRefresh is false', () async {
      when(() => mockRepository.getPosts(forceRefresh: false))
          .thenAnswer((_) async => tPosts);

      final result = await useCase(forceRefresh: false);

      expect(result, equals(tPosts));
      expect(result.length, equals(2));
      verify(() => mockRepository.getPosts(forceRefresh: false)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should forward forceRefresh = true to the repository', () async {
      when(() => mockRepository.getPosts(forceRefresh: true))
          .thenAnswer((_) async => tPosts);

      final result = await useCase(forceRefresh: true);

      expect(result, equals(tPosts));
      verify(() => mockRepository.getPosts(forceRefresh: true)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should propagate ServerFailure when repository fails', () async {
      when(() => mockRepository.getPosts(forceRefresh: any(named: 'forceRefresh')))
          .thenThrow(const ServerFailure('Server Error', 500));

      expect(
        () => useCase(forceRefresh: true),
        throwsA(isA<ServerFailure>()),
      );
      verify(() => mockRepository.getPosts(forceRefresh: true)).called(1);
    });
  });
}
