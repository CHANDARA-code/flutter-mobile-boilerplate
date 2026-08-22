import 'package:flutter_test/flutter_test.dart';
import 'package:mvc_pattern/controllers/post_controller.dart';
import 'package:mvc_pattern/models/post_model.dart';

void main() {
  group('MVC Architectural Contract & Separation Tests (R3)', () {
    test('PostModel is a pure immutable domain entity without Flutter UI coupling', () {
      final post = PostModel(
        id: 'contract_1',
        title: 'Contract Post',
        body: 'Verifying separation',
        author: 'Architect',
        createdAt: DateTime(2026, 1, 1),
      );

      // Verify immutability and independence from widgets/BuildContext
      expect(post, isA<PostModel>());
      expect(post.id, 'contract_1');

      final copy = post.copyWith(title: 'Updated Contract Post');
      expect(copy.id, post.id);
      expect(copy.title, 'Updated Contract Post');
      expect(post.title, 'Contract Post'); // Original instance unmodified
    });

    test('PostController manages state lifecycle without requiring BuildContext', () async {
      final controller = PostController();

      // Controller must be capable of full headless lifecycle
      expect(controller.posts, isEmpty);
      await controller.fetchPosts();
      expect(controller.posts, isNotEmpty);

      controller.setSearchQuery('Flutter');
      expect(controller.searchQuery, 'Flutter');

      final newPost = await controller.createPost(
        title: 'Headless Post',
        body: 'Created without UI tree',
        author: 'Automated Test',
      );
      expect(controller.posts.first.id, newPost.id);

      await controller.toggleFavorite(newPost.id);
      expect(controller.posts.first.isFavorite, isTrue);

      await controller.deletePost(newPost.id);
      expect(controller.posts.any((p) => p.id == newPost.id), isFalse);

      controller.dispose();
    });

    test('PostController notifies listeners deterministically on all state mutations', () async {
      final controller = PostController();
      int notificationCount = 0;
      controller.addListener(() {
        notificationCount++;
      });

      // 1. fetchPosts (at least 2 notifications: loading=true, loading=false)
      await controller.fetchPosts();
      final afterFetchCount = notificationCount;
      expect(afterFetchCount, greaterThanOrEqualTo(2));

      // 2. setSearchQuery (1 notification)
      controller.setSearchQuery('test');
      expect(notificationCount, afterFetchCount + 1);

      // 3. createPost (at least 2 notifications: loading=true, loading=false)
      final post = await controller.createPost(title: 'T', body: 'B', author: 'A');
      expect(notificationCount, greaterThanOrEqualTo(afterFetchCount + 3));

      // 4. toggleFavorite (1 notification)
      final countBeforeFav = notificationCount;
      await controller.toggleFavorite(post.id);
      expect(notificationCount, countBeforeFav + 1);

      // 5. deletePost (1 notification)
      final countBeforeDel = notificationCount;
      await controller.deletePost(post.id);
      expect(notificationCount, countBeforeDel + 1);

      controller.dispose();
    });
  });
}
