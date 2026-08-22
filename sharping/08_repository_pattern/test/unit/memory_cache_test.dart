import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/datasources/post_memory_cache.dart';
import 'package:repository_pattern/models/post_model.dart';

void main() {
  group('PostMemoryCache (L1 RAM Cache)', () {
    late PostMemoryCache memoryCache;

    final samplePosts = [
      PostModel(
        id: '1',
        title: 'Title 1',
        body: 'Body 1',
        author: 'Author 1',
        createdAt: DateTime(2026, 1, 1),
      ),
      PostModel(
        id: '2',
        title: 'Title 2',
        body: 'Body 2',
        author: 'Author 2',
        createdAt: DateTime(2026, 1, 2),
      ),
    ];

    setUp(() {
      memoryCache = PostMemoryCache(ttl: const Duration(seconds: 30));
    });

    test('initially is not valid and get() returns null', () {
      expect(memoryCache.isValid, isFalse);
      expect(memoryCache.get(), isNull);
    });

    test('put() populates cache, makes it valid, and updates dataSourceOrigin to RAM Cache', () {
      memoryCache.put(samplePosts);

      expect(memoryCache.isValid, isTrue);
      final retrieved = memoryCache.get();
      expect(retrieved, isNotNull);
      expect(retrieved!.length, equals(2));
      expect(retrieved.first.id, equals('1'));
      expect(retrieved.first.dataSourceOrigin, equals('⚡ RAM Cache (L1)'));
      expect(retrieved.last.dataSourceOrigin, equals('⚡ RAM Cache (L1)'));
    });

    test('cache expires and becomes invalid after TTL duration passes', () {
      fakeAsync((async) {
        final cacheWithShortTTL = PostMemoryCache(ttl: const Duration(seconds: 10));
        cacheWithShortTTL.put(samplePosts);

        expect(cacheWithShortTTL.isValid, isTrue);
        expect(cacheWithShortTTL.get(), isNotNull);

        // Advance 5 seconds (still valid)
        async.elapse(const Duration(seconds: 5));
        expect(cacheWithShortTTL.isValid, isTrue);
        expect(cacheWithShortTTL.get(), isNotNull);

        // Advance another 6 seconds (total 11s > 10s TTL)
        async.elapse(const Duration(seconds: 6));
        expect(cacheWithShortTTL.isValid, isFalse);
        expect(cacheWithShortTTL.get(), isNull);
      });
    });

    test('invalidate() immediately clears cache and resets validity', () {
      memoryCache.put(samplePosts);
      expect(memoryCache.isValid, isTrue);

      memoryCache.invalidate();
      expect(memoryCache.isValid, isFalse);
      expect(memoryCache.get(), isNull);
    });
  });
}
