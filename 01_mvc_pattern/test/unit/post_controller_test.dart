import 'package:flutter_test/flutter_test.dart';
import 'package:mvc_pattern/controllers/post_controller.dart';
import 'package:mvc_pattern/models/post_model.dart';

void main() {
  group('PostController Unit Tests (R1)', () {
    late PostController controller;

    setUp(() {
      controller = PostController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('initial state should be empty, not loading, and without errors', () {
      expect(controller.posts, isEmpty);
      expect(controller.filteredPosts, isEmpty);
      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
      expect(controller.searchQuery, isEmpty);
      expect(controller.isEmpty, isTrue);
    });

    test('fetchPosts() should transition through loading and populate default posts', () async {
      final listenerNotifications = <bool>[];
      controller.addListener(() {
        listenerNotifications.add(controller.isLoading);
      });

      final fetchFuture = controller.fetchPosts();
      expect(controller.isLoading, isTrue);
      expect(controller.errorMessage, isNull);

      await fetchFuture;

      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
      expect(controller.posts.length, equals(PostController.defaultInitialPosts.length));
      expect(controller.posts.first.title, 'Understanding MVC in Flutter');
      expect(listenerNotifications, contains(true));
      expect(listenerNotifications.last, isFalse);
    });

    test('fetchPosts(customPosts: ...) should populate custom post list', () async {
      final customPosts = [
        PostModel(
          id: 'custom_1',
          title: 'Custom Title',
          body: 'Custom Body',
          author: 'Tester',
          createdAt: DateTime(2026, 1, 1),
        ),
      ];

      await controller.fetchPosts(customPosts: customPosts);

      expect(controller.posts.length, 1);
      expect(controller.posts.first.id, 'custom_1');
      expect(controller.posts.first.title, 'Custom Title');
    });

    test('fetchPosts(simulateError: true) should set errorMessage and reset isLoading', () async {
      await controller.fetchPosts(simulateError: true);

      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNotNull);
      expect(controller.errorMessage, contains('Failed to load posts'));
      expect(controller.posts, isEmpty);
    });

    test('retry() should clear error and successfully fetch posts', () async {
      await controller.fetchPosts(simulateError: true);
      expect(controller.errorMessage, isNotNull);

      await controller.retry();

      expect(controller.errorMessage, isNull);
      expect(controller.posts, isNotEmpty);
    });

    test('clearError() should reset errorMessage to null', () async {
      await controller.fetchPosts(simulateError: true);
      expect(controller.errorMessage, isNotNull);

      controller.clearError();
      expect(controller.errorMessage, isNull);
    });

    test('setSearchQuery() should filter posts case-insensitively across title, body, and author', () async {
      await controller.fetchPosts();

      // Search by title keyword
      controller.setSearchQuery('fundamentals');
      expect(controller.filteredPosts.length, 1);
      expect(controller.filteredPosts.first.title, contains('Fundamentals'));

      // Search by author keyword
      controller.setSearchQuery('alice');
      expect(controller.filteredPosts.length, 1);
      expect(controller.filteredPosts.first.author, 'Alice Johnson');

      // Search by body keyword
      controller.setSearchQuery('declarative');
      expect(controller.filteredPosts.length, 1);
      expect(controller.filteredPosts.first.title, contains('Declarative UI'));

      // Non-matching search query
      controller.setSearchQuery('non_existent_keyword_xyz');
      expect(controller.filteredPosts, isEmpty);

      // Clearing query returns all posts
      controller.setSearchQuery('');
      expect(controller.filteredPosts.length, controller.posts.length);
    });

    test('createPost() should prepend new post to the list and notify listeners', () async {
      await controller.fetchPosts();
      final initialCount = controller.posts.length;

      final newPost = await controller.createPost(
        title: 'New Architecture Post',
        body: 'Testing post creation flow',
        author: 'Dave Miller',
        dataSourceOrigin: 'Local Storage',
      );

      expect(controller.posts.length, initialCount + 1);
      expect(controller.posts.first.id, newPost.id);
      expect(controller.posts.first.title, 'New Architecture Post');
      expect(controller.posts.first.author, 'Dave Miller');
      expect(controller.posts.first.dataSourceOrigin, 'Local Storage');
      expect(controller.posts.first.isFavorite, isFalse);
    });

    test('toggleFavorite() should flip favorite state of target post', () async {
      await controller.fetchPosts();
      final targetPost = controller.posts[1];
      final initialFavorite = targetPost.isFavorite;

      await controller.toggleFavorite(targetPost.id);

      expect(controller.posts[1].isFavorite, !initialFavorite);

      // Toggle again
      await controller.toggleFavorite(targetPost.id);
      expect(controller.posts[1].isFavorite, initialFavorite);
    });

    test('toggleFavorite() with non-existent id should do nothing', () async {
      await controller.fetchPosts();
      final initialLength = controller.posts.length;

      await controller.toggleFavorite('non_existent_id');

      expect(controller.posts.length, initialLength);
    });

    test('deletePost() should remove post by ID', () async {
      await controller.fetchPosts();
      final targetId = controller.posts.first.id;
      final initialLength = controller.posts.length;

      await controller.deletePost(targetId);

      expect(controller.posts.length, initialLength - 1);
      expect(controller.posts.any((p) => p.id == targetId), isFalse);
    });
  });
}
