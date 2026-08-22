import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repository_pattern/datasources/post_local_datasource.dart';
import 'package:repository_pattern/datasources/post_memory_cache.dart';
import 'package:repository_pattern/datasources/post_remote_datasource.dart';
import 'package:repository_pattern/models/post_model.dart';
import 'package:repository_pattern/repositories/post_repository_impl.dart';

class MockRemoteDataSource extends Mock implements PostRemoteDataSource {}
class MockLocalDataSource extends Mock implements PostLocalDataSource {}
class MockMemoryCache extends Mock implements PostMemoryCache {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      PostModel(
        id: 'fallback_id',
        title: 'fallback_title',
        body: 'fallback_body',
        author: 'fallback_author',
        createdAt: DateTime(2026, 1, 1),
      ),
    );
  });

  late PostRepositoryImpl repository;
  late MockRemoteDataSource mockRemoteDataSource;
  late MockLocalDataSource mockLocalDataSource;
  late MockMemoryCache mockMemoryCache;

  final tRamPosts = [
    PostModel(
      id: '1',
      title: 'RAM Title',
      body: 'RAM Body',
      author: 'RAM Author',
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: '⚡ RAM Cache (L1)',
    ),
  ];

  final tDiskPosts = [
    PostModel(
      id: '2',
      title: 'Disk Title',
      body: 'Disk Body',
      author: 'Disk Author',
      createdAt: DateTime(2026, 1, 2),
      dataSourceOrigin: '💾 Local Disk DB (L2)',
    ),
  ];

  final tCloudPosts = [
    PostModel(
      id: '3',
      title: 'Cloud Title',
      body: 'Cloud Body',
      author: 'Cloud Author',
      createdAt: DateTime(2026, 1, 3),
      dataSourceOrigin: '🌐 Remote Cloud API (L3)',
    ),
  ];

  setUp(() {
    mockRemoteDataSource = MockRemoteDataSource();
    mockLocalDataSource = MockLocalDataSource();
    mockMemoryCache = MockMemoryCache();

    repository = PostRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
      memoryCache: mockMemoryCache,
    );
  });

  group('PostRepositoryImpl - Multi-Tier Cascade', () {
    test('1. L1 RAM Cache Hit: returns memory posts directly without disk or network calls', () async {
      when(() => mockMemoryCache.get()).thenReturn(tRamPosts);

      final result = await repository.getPosts(forceRefresh: false);

      expect(result, equals(tRamPosts));
      verify(() => mockMemoryCache.get()).called(1);
      verifyZeroInteractions(mockRemoteDataSource);
      verifyZeroInteractions(mockLocalDataSource);
    });

    test('2. L3 Cloud Fetch: when RAM cache is empty and online, fetches L3, saves to L2 and L1', () async {
      when(() => mockMemoryCache.get()).thenReturn(null);
      when(() => mockRemoteDataSource.fetchFromApi()).thenAnswer((_) async => tCloudPosts);
      when(() => mockLocalDataSource.saveToDisk(any())).thenAnswer((_) async => {});
      when(() => mockMemoryCache.put(any())).thenReturn(null);

      final result = await repository.getPosts(forceRefresh: false);

      expect(result, equals(tCloudPosts));
      verify(() => mockRemoteDataSource.fetchFromApi()).called(1);
      verify(() => mockLocalDataSource.saveToDisk(tCloudPosts)).called(1);
      verify(() => mockMemoryCache.put(tCloudPosts)).called(1);
    });

    test('3. Force Refresh: bypasses L1 memory cache and calls L3 cloud endpoint', () async {
      when(() => mockRemoteDataSource.fetchFromApi()).thenAnswer((_) async => tCloudPosts);
      when(() => mockLocalDataSource.saveToDisk(any())).thenAnswer((_) async => {});
      when(() => mockMemoryCache.put(any())).thenReturn(null);

      final result = await repository.getPosts(forceRefresh: true);

      expect(result, equals(tCloudPosts));
      verifyNever(() => mockMemoryCache.get());
      verify(() => mockRemoteDataSource.fetchFromApi()).called(1);
    });

    test('4. L2 Disk Fallback when Offline: reads from L2 disk and repopulates L1 memory', () async {
      repository.isOnline = false;
      when(() => mockMemoryCache.get()).thenReturn(null);
      when(() => mockLocalDataSource.readFromDisk()).thenAnswer((_) async => tDiskPosts);
      when(() => mockMemoryCache.put(any())).thenReturn(null);

      final result = await repository.getPosts(forceRefresh: false);

      expect(result, equals(tDiskPosts));
      verify(() => mockLocalDataSource.readFromDisk()).called(1);
      verify(() => mockMemoryCache.put(tDiskPosts)).called(1);
      verifyZeroInteractions(mockRemoteDataSource);
    });

    test('5. Network Exception Fallback: falls back to L2 disk when L3 throws an error', () async {
      repository.isOnline = true;
      when(() => mockMemoryCache.get()).thenReturn(null);
      when(() => mockRemoteDataSource.fetchFromApi()).thenThrow(Exception('500 Server Error'));
      when(() => mockLocalDataSource.readFromDisk()).thenAnswer((_) async => tDiskPosts);
      when(() => mockMemoryCache.put(any())).thenReturn(null);

      final result = await repository.getPosts(forceRefresh: false);

      expect(result, equals(tDiskPosts));
      verify(() => mockRemoteDataSource.fetchFromApi()).called(1);
      verify(() => mockLocalDataSource.readFromDisk()).called(1);
      verify(() => mockMemoryCache.put(tDiskPosts)).called(1);
    });

    test('6. Offline Empty Failure: throws exception when offline and disk has no data', () async {
      repository.isOnline = false;
      when(() => mockMemoryCache.get()).thenReturn(null);
      when(() => mockLocalDataSource.readFromDisk()).thenAnswer((_) async => []);

      expect(
        () => repository.getPosts(forceRefresh: false),
        throwsA(isA<Exception>()),
      );
    });

    test('7. Online Create: creates on L3, inserts into L2 disk, invalidates L1 cache', () async {
      repository.isOnline = true;
      final createdModel = PostModel(
        id: 'new_3',
        title: 'New Online Title',
        body: 'New Online Body',
        author: 'Online Author',
        createdAt: DateTime(2026, 1, 1),
        dataSourceOrigin: '🌐 Remote Cloud API (L3)',
      );

      when(() => mockRemoteDataSource.createOnApi('New Online Title', 'New Online Body', 'Online Author'))
          .thenAnswer((_) async => createdModel);
      when(() => mockLocalDataSource.insertPostToDisk(any())).thenAnswer((_) async => {});
      when(() => mockMemoryCache.invalidate()).thenReturn(null);

      final result = await repository.createPost('New Online Title', 'New Online Body', 'Online Author');

      expect(result, equals(createdModel));
      verify(() => mockRemoteDataSource.createOnApi('New Online Title', 'New Online Body', 'Online Author')).called(1);
      verify(() => mockLocalDataSource.insertPostToDisk(createdModel)).called(1);
      verify(() => mockMemoryCache.invalidate()).called(1);
    });

    test('8. Offline Create: creates offline post, saves to L2 disk, invalidates L1 cache', () async {
      repository.isOnline = false;
      when(() => mockLocalDataSource.insertPostToDisk(any())).thenAnswer((_) async => {});
      when(() => mockMemoryCache.invalidate()).thenReturn(null);

      final result = await repository.createPost('Offline Title', 'Offline Body', 'Offline Author');

      expect(result.title, equals('Offline Title'));
      expect(result.body, equals('Offline Body'));
      expect(result.author, equals('Offline Author'));
      expect(result.dataSourceOrigin, contains('Saved Offline'));
      verifyZeroInteractions(mockRemoteDataSource);
      verify(() => mockLocalDataSource.insertPostToDisk(any())).called(1);
      verify(() => mockMemoryCache.invalidate()).called(1);
    });

    test('9. Toggle Favorite: updates disk storage and updates memory cache', () async {
      final posts = [
        PostModel(
          id: '1',
          title: 'Title',
          body: 'Body',
          author: 'Author',
          isFavorite: false,
          createdAt: DateTime(2026, 1, 1),
        ),
      ];

      when(() => mockLocalDataSource.readFromDisk()).thenAnswer((_) async => List.from(posts));
      when(() => mockLocalDataSource.saveToDisk(any())).thenAnswer((_) async => {});
      when(() => mockMemoryCache.put(any())).thenReturn(null);

      await repository.toggleFavorite('1');

      verify(() => mockLocalDataSource.readFromDisk()).called(1);
      verify(() => mockLocalDataSource.saveToDisk(any(that: predicate<List<PostModel>>((l) => l.first.isFavorite == true)))).called(1);
      verify(() => mockMemoryCache.put(any())).called(1);
    });

    test('10. Delete Post: removes from disk and invalidates memory cache', () async {
      when(() => mockLocalDataSource.deleteFromDisk('1')).thenAnswer((_) async => {});
      when(() => mockMemoryCache.invalidate()).thenReturn(null);

      await repository.deletePost('1');

      verify(() => mockLocalDataSource.deleteFromDisk('1')).called(1);
      verify(() => mockMemoryCache.invalidate()).called(1);
    });

    test('11. Clear Memory Cache: invokes memoryCache.invalidate()', () {
      when(() => mockMemoryCache.invalidate()).thenReturn(null);

      repository.clearMemoryCache();

      verify(() => mockMemoryCache.invalidate()).called(1);
    });
  });
}
