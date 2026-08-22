import 'package:flutter_test/flutter_test.dart';
import 'package:mvvm_pattern/models/post_model.dart';

void main() {
  group('PostModel Unit Tests (MVVM)', () {
    final sampleDate = DateTime(2026, 1, 15, 12, 0, 0);

    test('instantiates PostModel correctly with defaults', () {
      final post = PostModel(
        id: 'mvvm_1',
        title: 'MVVM Title',
        body: 'MVVM Body text',
        author: 'John Doe',
        createdAt: sampleDate,
      );

      expect(post.id, 'mvvm_1');
      expect(post.title, 'MVVM Title');
      expect(post.body, 'MVVM Body text');
      expect(post.author, 'John Doe');
      expect(post.isFavorite, false);
      expect(post.createdAt, sampleDate);
      expect(post.dataSourceOrigin, 'Local Memory');
    });

    test('creates updated instance via copyWith', () {
      final post = PostModel(
        id: 'mvvm_1',
        title: 'Original Title',
        body: 'Original Body',
        author: 'John Doe',
        isFavorite: false,
        createdAt: sampleDate,
      );

      final updated = post.copyWith(
        title: 'Updated Title',
        isFavorite: true,
        dataSourceOrigin: 'Remote Repository',
      );

      expect(updated.title, 'Updated Title');
      expect(updated.isFavorite, true);
      expect(updated.dataSourceOrigin, 'Remote Repository');
      expect(post.title, 'Original Title');
    });

    test('serializes to JSON via toJson', () {
      final post = PostModel(
        id: 'mvvm_2',
        title: 'JSON MVVM',
        body: 'JSON Body',
        author: 'Jane Doe',
        isFavorite: true,
        createdAt: sampleDate,
        dataSourceOrigin: 'Disk',
      );

      final json = post.toJson();
      expect(json['id'], 'mvvm_2');
      expect(json['title'], 'JSON MVVM');
      expect(json['isFavorite'], true);
      expect(json['dataSourceOrigin'], 'Disk');
    });

    test('deserializes from JSON via fromJson', () {
      final json = {
        'id': 'mvvm_3',
        'title': 'From JSON MVVM',
        'body': 'Parsed text',
        'author': 'Alex Smith',
        'isFavorite': true,
        'createdAt': sampleDate.toIso8601String(),
        'dataSourceOrigin': 'Network API',
      };

      final post = PostModel.fromJson(json);
      expect(post.id, 'mvvm_3');
      expect(post.title, 'From JSON MVVM');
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
