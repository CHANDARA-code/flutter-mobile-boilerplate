import 'package:flutter_test/flutter_test.dart';
import 'package:viper_pattern/entity/post_entity.dart';

void main() {
  group('PostEntity Unit Tests', () {
    final date = DateTime(2026, 1, 1, 12, 0);
    final entity1 = PostEntity(
      id: '1',
      title: 'VIPER Entity Title',
      body: 'VIPER Entity Body',
      author: 'VIPER Architect',
      isFavorite: false,
      createdAt: date,
      dataSourceOrigin: 'Local Memory',
    );

    test('PostEntity properties and copyWith', () {
      expect(entity1.id, equals('1'));
      expect(entity1.title, equals('VIPER Entity Title'));
      expect(entity1.body, equals('VIPER Entity Body'));
      expect(entity1.author, equals('VIPER Architect'));
      expect(entity1.isFavorite, isFalse);
      expect(entity1.createdAt, equals(date));
      expect(entity1.dataSourceOrigin, equals('Local Memory'));

      final updated = entity1.copyWith(
        isFavorite: true,
        title: 'Updated VIPER Title',
      );
      expect(updated.isFavorite, isTrue);
      expect(updated.title, equals('Updated VIPER Title'));
      expect(updated.id, equals('1'));
      expect(updated.body, equals('VIPER Entity Body'));
    });

    test('PostEntity serialization toJson and fromJson', () {
      final json = entity1.toJson();
      expect(json['id'], equals('1'));
      expect(json['title'], equals('VIPER Entity Title'));
      expect(json['body'], equals('VIPER Entity Body'));
      expect(json['author'], equals('VIPER Architect'));
      expect(json['isFavorite'], isFalse);
      expect(json['createdAt'], equals(date.toIso8601String()));
      expect(json['dataSourceOrigin'], equals('Local Memory'));

      final fromJsonEntity = PostEntity.fromJson(json);
      expect(fromJsonEntity, equals(entity1));
      expect(fromJsonEntity.hashCode, equals(entity1.hashCode));
    });

    test('PostEntity value equality, hashCode, and toString', () {
      final sameEntity = PostEntity(
        id: '1',
        title: 'VIPER Entity Title',
        body: 'VIPER Entity Body',
        author: 'VIPER Architect',
        isFavorite: false,
        createdAt: date,
        dataSourceOrigin: 'Local Memory',
      );
      final diffEntity = entity1.copyWith(id: '2');

      expect(entity1, equals(sameEntity));
      expect(entity1.hashCode, equals(sameEntity.hashCode));
      expect(entity1, isNot(equals(diffEntity)));
      expect(entity1.toString(), contains('PostEntity(id: 1, title: VIPER Entity Title'));
    });
  });
}
