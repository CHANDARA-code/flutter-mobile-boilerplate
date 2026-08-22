import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:clean_architecture/features/posts/domain/entities/post.dart';
import 'package:clean_architecture/features/posts/domain/repositories/post_repository.dart';
import 'package:clean_architecture/features/posts/domain/usecases/create_post.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late CreatePostUseCase useCase;
  late MockPostRepository mockRepository;

  final tCreatedPost = Post(
    id: '100',
    title: 'New Post Title',
    body: 'New Post Body Content',
    author: 'Author Name',
    isFavorite: false,
    createdAt: DateTime(2026, 1, 1),
    dataSourceOrigin: 'Test Origin',
  );

  setUp(() {
    mockRepository = MockPostRepository();
    useCase = CreatePostUseCase(mockRepository);
  });

  group('CreatePostUseCase', () {
    test('should create and return post via repository with valid parameters', () async {
      when(() => mockRepository.createPost('New Post Title', 'New Post Body Content', 'Author Name'))
          .thenAnswer((_) async => tCreatedPost);

      final result = await useCase('New Post Title', 'New Post Body Content', 'Author Name');

      expect(result, equals(tCreatedPost));
      verify(() => mockRepository.createPost('New Post Title', 'New Post Body Content', 'Author Name')).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should fallback to Anonymous author if empty author provided', () async {
      when(() => mockRepository.createPost('New Post Title', 'New Post Body Content', 'Anonymous'))
          .thenAnswer((_) async => tCreatedPost.copyWith(author: 'Anonymous'));

      final result = await useCase('New Post Title', 'New Post Body Content', '');

      expect(result.author, equals('Anonymous'));
      verify(() => mockRepository.createPost('New Post Title', 'New Post Body Content', 'Anonymous')).called(1);
    });

    test('should throw ArgumentError when title is empty', () async {
      expect(
        () => useCase('', 'Valid Body', 'Author'),
        throwsA(isA<ArgumentError>()),
      );
      verifyZeroInteractions(mockRepository);
    });

    test('should throw ArgumentError when body is empty', () async {
      expect(
        () => useCase('Valid Title', '   ', 'Author'),
        throwsA(isA<ArgumentError>()),
      );
      verifyZeroInteractions(mockRepository);
    });
  });
}
