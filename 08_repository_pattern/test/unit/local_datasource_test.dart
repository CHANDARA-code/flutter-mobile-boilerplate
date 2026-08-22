import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/datasources/post_local_datasource.dart';
import 'package:repository_pattern/models/post_model.dart';

void main() {
  group('PostLocalDataSource (L2 Disk DB)', () {
    late PostLocalDataSource localDataSource;

    final samplePosts = [
      PostModel(
        id: '10',
        title: 'Local Disk Architecture',
        body: 'Simulated SQLite persistent storage',
        author: 'Martin Fowler',
        createdAt: DateTime(2026, 1, 1),
      ),
      PostModel(
        id: '20',
        title: 'Offline Database',
        body: 'Local disk keeps user work safe',
        author: 'Uncle Bob',
        createdAt: DateTime(2026, 1, 2),
      ),
    ];

    setUp(() {
      localDataSource = PostLocalDataSource();
    });

    test('initially returns empty list from disk', () async {
      final diskPosts = await localDataSource.readFromDisk();
      expect(diskPosts, isEmpty);
    });

    test('saveToDisk stores and readFromDisk retrieves with L2 Disk DB origin tag', () async {
      await localDataSource.saveToDisk(samplePosts);
      final retrieved = await localDataSource.readFromDisk();

      expect(retrieved.length, equals(2));
      expect(retrieved.first.id, equals('10'));
      expect(retrieved.first.dataSourceOrigin, equals('💾 Local Disk DB (L2)'));
      expect(retrieved.last.dataSourceOrigin, equals('💾 Local Disk DB (L2)'));
    });

    test('insertPostToDisk prepends post to disk storage', () async {
      await localDataSource.saveToDisk(samplePosts);

      final newPost = PostModel(
        id: '30',
        title: 'Prepended Post',
        body: 'Should be at index 0',
        author: 'New Author',
        createdAt: DateTime(2026, 1, 3),
      );

      await localDataSource.insertPostToDisk(newPost);
      final retrieved = await localDataSource.readFromDisk();

      expect(retrieved.length, equals(3));
      expect(retrieved.first.id, equals('30'));
    });

    test('deleteFromDisk removes post by id', () async {
      await localDataSource.saveToDisk(samplePosts);
      expect((await localDataSource.readFromDisk()).length, equals(2));

      await localDataSource.deleteFromDisk('10');
      final retrieved = await localDataSource.readFromDisk();

      expect(retrieved.length, equals(1));
      expect(retrieved.first.id, equals('20'));
    });
  });
}
