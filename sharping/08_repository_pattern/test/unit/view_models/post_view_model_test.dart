import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repository_pattern/models/post_model.dart';
import 'package:repository_pattern/presentation/view_models/post_view_model.dart';
import 'package:repository_pattern/repositories/post_repository.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late MockPostRepository mockRepository;
  late PostViewModel viewModel;

  final samplePosts = [
    PostModel(
      id: '1',
      title: 'First Post',
      body: 'Body 1',
      author: 'Author A',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: '🌐 Cloud API',
    ),
    PostModel(
      id: '2',
      title: 'Second Post',
      body: 'Body 2',
      author: 'Author B',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 2),
      dataSourceOrigin: '💾 Local Disk',
    ),
  ];

  setUp(() {
    mockRepository = MockPostRepository();
    when(() => mockRepository.isOnline).thenReturn(true);
    when(() => mockRepository.getPosts(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => samplePosts);
    viewModel = PostViewModel(repository: mockRepository);
  });

  group('PostViewModel Unit Tests', () {
    test('initial state is correct', () {
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.posts, isEmpty);
      expect(viewModel.isOnline, isTrue);
      expect(viewModel.searchQuery, isEmpty);
    });

    test('fetchPosts populates posts and notifies listeners', () async {
      int notifyCount = 0;
      viewModel.addListener(() => notifyCount++);

      await viewModel.fetchPosts();

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.posts.length, equals(2));
      expect(viewModel.errorMessage, isNull);
      expect(notifyCount, greaterThan(0));
    });

    test('fetchPosts sets errorMessage on repository exception', () async {
      when(() => mockRepository.getPosts(forceRefresh: any(named: 'forceRefresh')))
          .thenThrow(Exception('Server unreachable'));

      await viewModel.fetchPosts();

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, equals('Server unreachable'));
      expect(viewModel.posts, isEmpty);
    });

    test('setSearchQuery filters posts by title, body, and author', () async {
      await viewModel.fetchPosts();

      viewModel.setSearchQuery('First');
      expect(viewModel.posts.length, equals(1));
      expect(viewModel.posts.first.title, equals('First Post'));

      viewModel.setSearchQuery('Author B');
      expect(viewModel.posts.length, equals(1));
      expect(viewModel.posts.first.author, equals('Author B'));

      viewModel.setSearchQuery('NonExistent');
      expect(viewModel.posts, isEmpty);

      viewModel.setSearchQuery('');
      expect(viewModel.posts.length, equals(2));
    });

    test('toggleFavorite updates post favorite status in-memory and in repository', () async {
      when(() => mockRepository.toggleFavorite('1')).thenAnswer((_) async {});
      await viewModel.fetchPosts();

      await viewModel.toggleFavorite('1');

      final updated = viewModel.posts.firstWhere((p) => p.id == '1');
      expect(updated.isFavorite, isTrue);
      verify(() => mockRepository.toggleFavorite('1')).called(1);
    });

    test('createPost adds new post to the top of list', () async {
      final newPost = PostModel(
        id: '3',
        title: 'New Title',
        body: 'New Body',
        author: 'New Author',
        createdAt: DateTime.now(),
        dataSourceOrigin: '🌐 Cloud API',
      );

      when(() => mockRepository.createPost('New Title', 'New Body', 'New Author'))
          .thenAnswer((_) async => newPost);

      final success = await viewModel.createPost('New Title', 'New Body', 'New Author');

      expect(success, isTrue);
      expect(viewModel.posts.length, equals(1));
      expect(viewModel.posts.first.id, equals('3'));
    });

    test('setOnlineMode updates repository and triggers fetch', () async {
      viewModel.setOnlineMode(false);

      expect(viewModel.isOnline, isFalse);
      verify(() => mockRepository.isOnline = false).called(1);
    });
  });
}
