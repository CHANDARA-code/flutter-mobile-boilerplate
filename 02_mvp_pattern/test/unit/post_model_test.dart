import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_pattern/models/post_model.dart';

void main() {
  group('PostModel Unit Tests (MVP)', () {
    final sampleDate = DateTime(2026, 1, 15, 12, 0, 0);

    test('instantiates PostModel with default and custom values', () {
      final post = PostModel(
        id: 'mvp_p1',
        title: 'MVP Title',
        body: 'MVP Body text',
        author: 'John Doe',
        createdAt: sampleDate,
      );

      expect(post.id, 'mvp_p1');
      expect(post.title, 'MVP Title');
      expect(post.body, 'MVP Body text');
      expect(post.author, 'John Doe');
      expect(post.isFavorite, false);
      expect(post.createdAt, sampleDate);
      expect(post.dataSourceOrigin, 'Local Memory');
    });

    test('creates updated instance via copyWith', () {
      final post = PostModel(
        id: 'mvp_p1',
        title: 'Original Title',
        body: 'Original Body',
        author: 'John Doe',
        isFavorite: false,
        createdAt: sampleDate,
      );

      final updated = post.copyWith(
        title: 'Updated Title',
        isFavorite: true,
        dataSourceOrigin: 'Remote API',
      );

      expect(updated.title, 'Updated Title');
      expect(updated.isFavorite, true);
      expect(updated.dataSourceOrigin, 'Remote API');
      expect(post.title, 'Original Title');
    });

    test('serializes to JSON via toJson', () {
      final post = PostModel(
        id: 'mvp_p2',
        title: 'JSON MVP',
        body: 'JSON Body',
        author: 'Jane Doe',
        isFavorite: true,
        createdAt: sampleDate,
        dataSourceOrigin: 'Disk',
      );

      final json = post.toJson();
      expect(json['id'], 'mvp_p2');
      expect(json['title'], 'JSON MVP');
      expect(json['isFavorite'], true);
      expect(json['dataSourceOrigin'], 'Disk');
    });

    test('deserializes from JSON via fromJson', () {
      final json = {
        'id': 'mvp_p3',
        'title': 'From JSON MVP',
        'body': 'Parsed text',
        'author': 'Alex Smith',
        'isFavorite': true,
        'createdAt': sampleDate.toIso8601String(),
        'dataSourceOrigin': 'Network API',
      };

      final post = PostModel.fromJson(json);
      expect(post.id, 'mvp_p3');
      expect(post.title, 'From JSON MVP');
      expect(post.isFavorite, true);
      expect(post.dataSourceOrigin, 'Network API');
    });

    test('supports value equality and hashCodes', () {
      final p1 = PostModel(
        id: '1',
        title: 'T',
        body: 'B',
        author: 'A',
        createdAt: sampleDate,
      );
      final p2 = PostModel(
        id: '1',
        title: 'T',
        body: 'B',
        author: 'A',
        createdAt: sampleDate,
      );

      expect(p1, equals(p2));
      expect(p1.hashCode, equals(p2.hashCode));
    });
  });
}
