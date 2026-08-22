import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/datasources/post_local_datasource.dart';
import 'package:repository_pattern/datasources/post_memory_cache.dart';
import 'package:repository_pattern/datasources/post_remote_datasource.dart';
import 'package:repository_pattern/repositories/post_repository.dart';
import 'package:repository_pattern/repositories/post_repository_impl.dart';

void main() {
  group('Multi-Tier Cache Cascade Architectural Contract', () {
    late PostMemoryCache memoryCache;
    late PostLocalDataSource localDataSource;
    late PostRemoteDataSource remoteDataSource;
    late PostRepository repository;

    setUp(() {
      memoryCache = PostMemoryCache(ttl: const Duration(seconds: 30));
      localDataSource = PostLocalDataSource();
      remoteDataSource = PostRemoteDataSource();
      repository = PostRepositoryImpl(
        remoteDataSource: remoteDataSource,
        localDataSource: localDataSource,
        memoryCache: memoryCache,
      );
    });

    test('State Machine Cascade: L3 Cloud -> L1 RAM -> L2 Disk (Offline) -> L3 Reconnect', () async {
      // Step 1: Initial Online Request -> Should pull from L3 Cloud API
      final step1Posts = await repository.getPosts(forceRefresh: false);
      expect(step1Posts, isNotEmpty);
      expect(step1Posts.first.dataSourceOrigin, equals('🌐 Remote Cloud API (L3)'));

      // Step 2: Immediate subsequent request within TTL -> Should be served from L1 RAM Cache
      final step2Posts = await repository.getPosts(forceRefresh: false);
      expect(step2Posts, isNotEmpty);
      expect(step2Posts.first.dataSourceOrigin, equals('⚡ RAM Cache (L1)'));

      // Step 3: Simulate Network Outage & Invalidate RAM -> Should fallback cleanly to L2 Local Disk DB
      repository.isOnline = false;
      repository.clearMemoryCache();

      final step3Posts = await repository.getPosts(forceRefresh: false);
      expect(step3Posts, isNotEmpty);
      expect(step3Posts.first.dataSourceOrigin, equals('💾 Local Disk DB (L2)'));

      // Step 4: Create new post while offline -> Should persist to L2 Disk and invalidate L1
      final offlineCreated = await repository.createPost(
        'Offline Contract Post',
        'Saved during network outage',
        'Field Auditor',
      );
      expect(offlineCreated.dataSourceOrigin, contains('Saved Offline'));

      // Step 5: Query again while offline -> Served from L2 Disk (or newly cached L1) and contains offline post
      final step5Posts = await repository.getPosts(forceRefresh: false);
      expect(step5Posts.any((p) => p.title == 'Offline Contract Post'), isTrue);

      // Step 6: Reconnect Network & Force Refresh -> Syncs with L3 Cloud API
      repository.isOnline = true;
      final step6Posts = await repository.getPosts(forceRefresh: true);
      expect(step6Posts.first.dataSourceOrigin, equals('🌐 Remote Cloud API (L3)'));
    });

    test('PostRepository contract encapsulation: UI depends strictly on interface', () {
      expect(repository, isA<PostRepository>());
      expect(repository.isOnline, isTrue);
    });
  });
}
