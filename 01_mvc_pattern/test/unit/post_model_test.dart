import 'package:flutter_test/flutter_test.dart';
import 'package:mvc_pattern/models/post_model.dart';

void main() {
  group('PostModel Unit Tests', () {
    final sampleDate = DateTime(2026, 1, 15, 12, 0, 0);

    test('should instantiate PostModel with default values', () {
      final post = PostModel(
        id: '1',
        title: 'Title',
        body: 'Body text',
        author: 'John Doe',
        createdAt: sampleDate,
      );

      expect(post.id, '1');
      expect(post.title, 'Title');
      expect(post.body, 'Body text');
      expect(post.author, 'John Doe');
      expect(post.isFavorite, false);
      expect(post.createdAt, sampleDate);
      expect(post.dataSourceOrigin, 'Local Memory');
    });

    test('should create copy with updated fields using copyWith', () {
      final post = PostModel(
        id: '1',
        title: 'Original Title',
        body: 'Original Body',
        author: 'John Doe',
        isFavorite: false,
        createdAt: sampleDate,
        dataSourceOrigin: 'Local Memory',
      );

      final updated = post.copyWith(
        title: 'Updated Title',
        isFavorite: true,
        dataSourceOrigin: 'Network API',
      );

      expect(updated.id, '1');
      expect(updated.title, 'Updated Title');
      expect(updated.body, 'Original Body');
      expect(updated.author, 'John Doe');
      expect(updated.isFavorite, true);
      expect(updated.createdAt, sampleDate);
      expect(updated.dataSourceOrigin, 'Network API');
    });

    test('should serialize to JSON correctly via toJson', () {
      final post = PostModel(
        id: 'p100',
        title: 'JSON Test',
        body: 'Testing serialization',
        author: 'Jane Doe',
        isFavorite: true,
        createdAt: sampleDate,
        dataSourceOrigin: 'Disk Cache',
      );

      final json = post.toJson();

      expect(json['id'], 'p100');
      expect(json['title'], 'JSON Test');
      expect(json['body'], 'Testing serialization');
      expect(json['author'], 'Jane Doe');
      expect(json['isFavorite'], true);
      expect(json['createdAt'], sampleDate.toIso8601String());
      expect(json['dataSourceOrigin'], 'Disk Cache');
    });

    test('should deserialize from JSON correctly via fromJson', () {
      final json = {
        'id': 'p200',
        'title': 'Parsed Post',
        'body': 'Parsed content',
        'author': 'Alex Smith',
        'isFavorite': true,
        'createdAt': sampleDate.toIso8601String(),
        'dataSourceOrigin': 'Network API',
      };

      final post = PostModel.fromJson(json);

      expect(post.id, 'p200');
      expect(post.title, 'Parsed Post');
      expect(post.body, 'Parsed content');
      expect(post.author, 'Alex Smith');
      expect(post.isFavorite, true);
      expect(post.createdAt, sampleDate);
      expect(post.dataSourceOrigin, 'Network API');
    });

    test('should handle missing optional JSON keys gracefully in fromJson', () {
      final json = {
        'id': 'p300',
        'title': 'Minimal Post',
        'body': 'Minimal content',
        'author': 'Alex Smith',
        'createdAt': sampleDate.toIso8601String(),
      };

      final post = PostModel.fromJson(json);

      expect(post.isFavorite, false);
      expect(post.dataSourceOrigin, 'Local Memory');
    });

    test('should support value equality and identical hashCodes', () {
      final post1 = PostModel(
        id: '1',
        title: 'Title',
        body: 'Body',
        author: 'Author',
        isFavorite: false,
        createdAt: sampleDate,
        dataSourceOrigin: 'Local',
      );

      final post2 = PostModel(
        id: '1',
        title: 'Title',
        body: 'Body',
        author: 'Author',
        isFavorite: false,
        createdAt: sampleDate,
        dataSourceOrigin: 'Local',
      );

      final post3 = post1.copyWith(title: 'Different Title');

      expect(post1, equals(post2));
      expect(post1.hashCode, equals(post2.hashCode));
      expect(post1, isNot(equals(post3)));
    });

    test('should provide informative toString output', () {
      final post = PostModel(
        id: '1',
        title: 'Title',
        body: 'Body',
        author: 'Author',
        isFavorite: true,
        createdAt: sampleDate,
      );

      expect(post.toString(), contains('PostModel(id: 1, title: Title, author: Author, isFavorite: true'));
    });
  });
}
