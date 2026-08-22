import 'package:flutter_test/flutter_test.dart';
import 'package:clean_architecture/features/posts/data/datasources/post_local_data_source.dart';
import 'package:clean_architecture/features/posts/data/datasources/post_remote_data_source.dart';
import 'package:clean_architecture/features/posts/data/models/post_model.dart';

void main() {
  group('PostRemoteDataSourceImpl', () {
    late PostRemoteDataSourceImpl remoteDataSource;

    setUp(() {
      remoteDataSource = PostRemoteDataSourceImpl();
    });

    test('fetchPosts returns list of PostModel from remote database', () async {
      final result = await remoteDataSource.fetchPosts();

      expect(result, isNotEmpty);
      expect(result.first.id, equals('clean_101'));
      expect(result.first.dataSourceOrigin, contains('Remote'));
    });

    test('createPost adds new post to remote database and returns it', () async {
      final created = await remoteDataSource.createPost(
        'New Clean Title',
        'New Clean Body',
        'Uncle Bob',
      );

      expect(created.title, equals('New Clean Title'));
      expect(created.body, equals('New Clean Body'));
      expect(created.author, equals('Uncle Bob'));

      final allPosts = await remoteDataSource.fetchPosts();
      expect(allPosts.first.id, equals(created.id));
    });
  });

  group('PostLocalDataSourceImpl', () {
    late PostLocalDataSourceImpl localDataSource;

    setUp(() {
      localDataSource = PostLocalDataSourceImpl();
    });

    test('initially returns empty list from cache', () async {
      final result = await localDataSource.getLastPosts();
      expect(result, isEmpty);
    });

    test('cachePosts persists and getLastPosts retrieves with local origin', () async {
      final posts = [
        PostModel(
          id: 'local_1',
          title: 'Local 1',
          body: 'Body 1',
          author: 'Author 1',
          createdAt: DateTime(2026, 1, 1),
        ),
      ];

      await localDataSource.cachePosts(posts);
      final retrieved = await localDataSource.getLastPosts();

      expect(retrieved.length, equals(1));
      expect(retrieved.first.id, equals('local_1'));
      expect(retrieved.first.dataSourceOrigin, contains('Local'));
    });

    test('insertPost adds post to beginning of storage', () async {
      final post1 = PostModel(
        id: '1',
        title: 'Post 1',
        body: 'Body 1',
        author: 'A1',
        createdAt: DateTime(2026, 1, 1),
      );
      final post2 = PostModel(
        id: '2',
        title: 'Post 2',
        body: 'Body 2',
        author: 'A2',
        createdAt: DateTime(2026, 1, 2),
      );

      await localDataSource.cachePosts([post1]);
      await localDataSource.insertPost(post2);

      final retrieved = await localDataSource.getLastPosts();
      expect(retrieved.length, equals(2));
      expect(retrieved.first.id, equals('2'));
    });

    test('deletePost removes post from storage', () async {
      final post = PostModel(
        id: 'to_delete',
        title: 'Delete Me',
        body: 'Body',
        author: 'A',
        createdAt: DateTime(2026, 1, 1),
      );

      await localDataSource.cachePosts([post]);
      expect((await localDataSource.getLastPosts()).length, equals(1));

      await localDataSource.deletePost('to_delete');
      expect((await localDataSource.getLastPosts()), isEmpty);
    });

    test('clearCache empties storage', () async {
      final post = PostModel(
        id: 'post_1',
        title: 'Title',
        body: 'Body',
        author: 'A',
        createdAt: DateTime(2026, 1, 1),
      );

      await localDataSource.cachePosts([post]);
      await localDataSource.clearCache();

      expect(await localDataSource.getLastPosts(), isEmpty);
    });
  });
}
