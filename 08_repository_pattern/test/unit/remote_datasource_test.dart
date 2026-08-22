import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/datasources/post_remote_datasource.dart';

void main() {
  group('PostRemoteDataSource (L3 Cloud Network API)', () {
    late PostRemoteDataSource remoteDataSource;

    setUp(() {
      remoteDataSource = PostRemoteDataSource();
    });

    test('fetchFromApi returns predefined mock posts with L3 origin tag', () async {
      final posts = await remoteDataSource.fetchFromApi();

      expect(posts, isNotEmpty);
      expect(posts.length, equals(3));
      expect(posts.first.id, equals('701'));
      expect(posts.first.title, contains('Multi-Tier Caching'));
      expect(posts.first.dataSourceOrigin, equals('🌐 Remote Cloud API (L3)'));
    });

    test('createOnApi creates and returns a new PostModel with L3 origin tag', () async {
      final created = await remoteDataSource.createOnApi(
        'Cloud Endpoint Post',
        'Payload created via HTTP endpoint',
        'API Tester',
      );

      expect(created.id, isNotEmpty);
      expect(created.title, equals('Cloud Endpoint Post'));
      expect(created.body, equals('Payload created via HTTP endpoint'));
      expect(created.author, equals('API Tester'));
      expect(created.dataSourceOrigin, equals('🌐 Remote Cloud API (L3)'));
    });
  });
}
