import 'package:flutter_test/flutter_test.dart';
import 'package:modular_pattern/modules/posts/posts_module.dart';

void main() {
  group('PostService (Posts Module State)', () {
    late PostService postService;

    setUp(() {
      postService = PostService();
    });

    test('initial state contains default seed posts and empty search', () {
      expect(postService.posts, isNotEmpty);
      expect(postService.posts.length, equals(3));
      expect(postService.searchQuery, isEmpty);
      expect(postService.isLoading, isFalse);
    });

    test('fetchPosts updates loading flag during async delay', () async {
      final future = postService.fetchPosts();
      expect(postService.isLoading, isTrue);

      await future;
      expect(postService.isLoading, isFalse);
    });

    test('createPost inserts new post at index 0 and notifies listeners', () async {
      int notifications = 0;
      postService.addListener(() => notifications++);

      final newPost = await postService.createPost(
        'Dynamic Routing Post',
        'Module routing via registry',
        'Test Author',
      );

      expect(newPost.title, equals('Dynamic Routing Post'));
      expect(newPost.author, equals('Test Author'));
      expect(postService.posts.first, equals(newPost));
      expect(notifications, greaterThan(0));
    });

    test('toggleFavorite updates favorite status on target post', () {
      final targetId = postService.posts.first.id;
      final initialFav = postService.posts.first.isFavorite;

      postService.toggleFavorite(targetId);
      expect(postService.posts.first.isFavorite, equals(!initialFav));

      postService.toggleFavorite(targetId);
      expect(postService.posts.first.isFavorite, equals(initialFav));
    });

    test('deletePost removes target post from list', () {
      final targetId = postService.posts.first.id;
      final initialCount = postService.posts.length;

      postService.deletePost(targetId);

      expect(postService.posts.length, equals(initialCount - 1));
      expect(postService.posts.any((p) => p.id == targetId), isFalse);
    });

    test('search filters posts in memory and clearSearch restores list', () {
      postService.search('Route Table');
      expect(postService.posts.length, equals(1));
      expect(postService.posts.first.title, contains('Dynamic Route'));

      postService.clearSearch();
      expect(postService.posts.length, equals(3));
    });
  });
}
