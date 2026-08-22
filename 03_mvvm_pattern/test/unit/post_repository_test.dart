import 'package:flutter_test/flutter_test.dart';
import 'package:mvvm_pattern/models/post_model.dart';
import 'package:mvvm_pattern/repositories/post_repository.dart';

void main() {
  group('PostRepositoryImpl Unit Tests', () {
    late PostRepositoryImpl repository;

    setUp(() {
      repository = PostRepositoryImpl();
    });

    test('fetchPosts() returns default seeded posts', () async {
      final posts = await repository.fetchPosts();

      expect(posts, isNotEmpty);
      expect(posts.length, 3);
      expect(posts.first.title, 'Reactive Architecture with MVVM');
      expect(posts.first.author, 'Alice Johnson');
    });

    test('fetchPosts() throws exception when shouldSimulateError is true', () async {
      repository.shouldSimulateError = true;

      expect(
        () => repository.fetchPosts(),
        throwsA(isA<Exception>()),
      );
    });

    test('createPost() inserts new post at the top of the repository', () async {
      final created = await repository.createPost(
        title: 'New Repository Post',
        body: 'Post content in repository',
        author: 'Dev Author',
        dataSourceOrigin: 'Custom Cache',
      );

      expect(created.title, 'New Repository Post');
      expect(created.author, 'Dev Author');
      expect(created.dataSourceOrigin, 'Custom Cache');

      final allPosts = await repository.fetchPosts();
      expect(allPosts.first.id, created.id);
      expect(allPosts.length, 4);
    });

    test('toggleFavorite() updates favorite state of targeted post', () async {
      final posts = await repository.fetchPosts();
      final target = posts[1];
      expect(target.isFavorite, isFalse);

      final updated = await repository.toggleFavorite(target.id);
      expect(updated.isFavorite, isTrue);

      final refreshed = await repository.fetchPosts();
      expect(refreshed[1].isFavorite, isTrue);
    });

    test('toggleFavorite() throws exception for non-existent post', () async {
      expect(
        () => repository.toggleFavorite('non_existent_id'),
        throwsA(isA<Exception>()),
      );
    });

    test('deletePost() removes target post from repository', () async {
      final posts = await repository.fetchPosts();
      final targetId = posts.first.id;

      await repository.deletePost(targetId);

      final remaining = await repository.fetchPosts();
      expect(remaining.length, posts.length - 1);
      expect(remaining.any((p) => p.id == targetId), isFalse);
    });

    test('deletePost() throws exception for non-existent post', () async {
      expect(
        () => repository.deletePost('invalid_delete_id'),
        throwsA(isA<Exception>()),
      );
    });
  });
}
