import 'package:flutter_test/flutter_test.dart';
import 'package:mvvm_pattern/models/post_model.dart';
import 'package:mvvm_pattern/repositories/post_repository.dart';
import 'package:mvvm_pattern/view_models/post_view_model.dart';

/// Fake repository for isolated ViewModel unit testing.
class FakePostRepository implements PostRepository {
  List<PostModel> posts = [];
  bool shouldThrow = false;
  String errorMessage = 'Simulated repository failure';

  @override
  Future<List<PostModel>> fetchPosts({bool forceRefresh = false}) async {
    if (shouldThrow) throw Exception(errorMessage);
    return List.from(posts);
  }

  @override
  Future<PostModel> createPost({
    required String title,
    required String body,
    required String author,
    String? dataSourceOrigin,
  }) async {
    if (shouldThrow) throw Exception(errorMessage);
    final newPost = PostModel(
      id: 'fake_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      author: author,
      createdAt: DateTime.now(),
      dataSourceOrigin: dataSourceOrigin ?? 'Fake',
    );
    posts.insert(0, newPost);
    return newPost;
  }

  @override
  Future<PostModel> toggleFavorite(String id) async {
    if (shouldThrow) throw Exception(errorMessage);
    final index = posts.indexWhere((p) => p.id == id);
    if (index == -1) throw Exception('Not found');
    final updated = posts[index].copyWith(isFavorite: !posts[index].isFavorite);
    posts[index] = updated;
    return updated;
  }

  @override
  Future<void> deletePost(String id) async {
    if (shouldThrow) throw Exception(errorMessage);
    posts.removeWhere((p) => p.id == id);
  }
}

void main() {
  group('PostViewModel Unit Tests (R1 - State Observables)', () {
    late FakePostRepository fakeRepository;
    late PostViewModel viewModel;

    setUp(() {
      fakeRepository = FakePostRepository();
      fakeRepository.posts = [
        PostModel(
          id: '1',
          title: 'MVVM Reactive Programming',
          body: 'ChangeNotifier allows UI components to observe state.',
          author: 'Alice',
          isFavorite: false,
          createdAt: DateTime(2026, 1, 1),
        ),
        PostModel(
          id: '2',
          title: 'Repository Inversion',
          body: 'Dependency injection makes testing easy.',
          author: 'Bob',
          isFavorite: true,
          createdAt: DateTime(2026, 1, 2),
        ),
      ];
      viewModel = PostViewModel(repository: fakeRepository);
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('initial state has empty posts and not loading', () {
      expect(viewModel.posts, isEmpty);
      expect(viewModel.filteredPosts, isEmpty);
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.searchQuery, isEmpty);
      expect(viewModel.isEmpty, isTrue);
    });

    test('loadPosts() transitions through loading state and populates posts', () async {
      final loadingStates = <bool>[];
      viewModel.addListener(() {
        loadingStates.add(viewModel.isLoading);
      });

      final future = viewModel.loadPosts();
      expect(viewModel.isLoading, isTrue);

      await future;

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.posts.length, 2);
      expect(viewModel.errorMessage, isNull);
      expect(loadingStates, contains(true));
      expect(loadingStates.last, isFalse);
    });

    test('loadPosts() records errorMessage when repository fails', () async {
      fakeRepository.shouldThrow = true;

      await viewModel.loadPosts();

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, 'Simulated repository failure');
      expect(viewModel.posts, isEmpty);
    });

    test('retry() clears error and successfully loads posts', () async {
      fakeRepository.shouldThrow = true;
      await viewModel.loadPosts();
      expect(viewModel.errorMessage, isNotNull);

      fakeRepository.shouldThrow = false;
      await viewModel.retry();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.posts.length, 2);
    });

    test('clearError() resets errorMessage to null', () async {
      fakeRepository.shouldThrow = true;
      await viewModel.loadPosts();
      expect(viewModel.errorMessage, isNotNull);

      viewModel.clearError();
      expect(viewModel.errorMessage, isNull);
    });

    test('setSearchQuery() filters posts case-insensitively across title, body, and author', () async {
      await viewModel.loadPosts();

      // Search by title
      viewModel.setSearchQuery('Reactive');
      expect(viewModel.filteredPosts.length, 1);
      expect(viewModel.filteredPosts.first.title, contains('Reactive'));

      // Search by author
      viewModel.setSearchQuery('bob');
      expect(viewModel.filteredPosts.length, 1);
      expect(viewModel.filteredPosts.first.author, 'Bob');

      // Search by body
      viewModel.setSearchQuery('injection');
      expect(viewModel.filteredPosts.length, 1);
      expect(viewModel.filteredPosts.first.id, '2');

      // Search non-matching
      viewModel.setSearchQuery('non_matching_query_999');
      expect(viewModel.filteredPosts, isEmpty);

      // Clear search
      viewModel.setSearchQuery('');
      expect(viewModel.filteredPosts.length, 2);
    });

    test('createPost() prepends new post to posts list and notifies listeners', () async {
      await viewModel.loadPosts();

      final created = await viewModel.createPost(
        title: 'New MVVM Post',
        body: 'Post content',
        author: 'Tester',
        dataSourceOrigin: 'Test Origin',
      );

      expect(created, isNotNull);
      expect(viewModel.posts.first.title, 'New MVVM Post');
      expect(viewModel.posts.length, 3);
    });

    test('toggleFavorite() toggles favorite on post', () async {
      await viewModel.loadPosts();
      final post1 = viewModel.posts.first;
      expect(post1.isFavorite, isFalse);

      await viewModel.toggleFavorite(post1.id);
      expect(viewModel.posts.first.isFavorite, isTrue);

      await viewModel.toggleFavorite(post1.id);
      expect(viewModel.posts.first.isFavorite, isFalse);
    });

    test('deletePost() removes post from list', () async {
      await viewModel.loadPosts();
      final targetId = viewModel.posts.first.id;

      await viewModel.deletePost(targetId);

      expect(viewModel.posts.length, 1);
      expect(viewModel.posts.any((p) => p.id == targetId), isFalse);
    });
  });
}
