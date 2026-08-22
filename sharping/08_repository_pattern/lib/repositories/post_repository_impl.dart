import '../datasources/post_local_datasource.dart';
import '../datasources/post_memory_cache.dart';
import '../datasources/post_remote_datasource.dart';
import '../models/post_model.dart';
import 'post_repository.dart';

/// Concrete Repository Implementation: Orchestrates L1, L2, L3 data flows
class PostRepositoryImpl implements PostRepository {

  PostRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.memoryCache,
  });
  final PostRemoteDataSource remoteDataSource;
  final PostLocalDataSource localDataSource;
  final PostMemoryCache memoryCache;

  bool _isOnline = true;

  @override
  bool get isOnline => _isOnline;

  @override
  set isOnline(bool value) {
    _isOnline = value;
  }

  @override
  Future<List<PostModel>> getPosts({bool forceRefresh = false}) async {
    // 1. Check L1 Memory Cache (if not forcing refresh)
    if (!forceRefresh) {
      final memPosts = memoryCache.get();
      if (memPosts != null && memPosts.isNotEmpty) {
        return memPosts;
      }
    }

    // 2. If Online: Fetch from L3 Cloud API, update L2 Disk & L1 Memory
    if (_isOnline) {
      try {
        final remotePosts = await remoteDataSource.fetchFromApi();
        // Persist to L2 Disk
        await localDataSource.saveToDisk(remotePosts);
        // Save to L1 Memory
        memoryCache.put(remotePosts);
        return remotePosts;
      } catch (_) {
        // Fallback to L2 Disk if network failed unexpectedly
      }
    }

    // 3. If Offline or Network Failed: Read from L2 Local Disk
    final diskPosts = await localDataSource.readFromDisk();
    if (diskPosts.isNotEmpty) {
      memoryCache.put(diskPosts);
      return diskPosts;
    }

    // 4. No cache available while offline
    throw Exception('Offline: No cached data available on local storage.');
  }

  @override
  Future<PostModel> createPost(String title, String body, String author) async {
    if (_isOnline) {
      final post = await remoteDataSource.createOnApi(title, body, author);
      await localDataSource.insertPostToDisk(post);
      memoryCache.invalidate();
      return post;
    } else {
      // Offline creation: Store in local disk directly
      final offlinePost = PostModel(
        id: 'offline_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        body: body,
        author: author,
        createdAt: DateTime.now(),
        dataSourceOrigin: '💾 Local Disk (Saved Offline)',
      );
      await localDataSource.insertPostToDisk(offlinePost);
      memoryCache.invalidate();
      return offlinePost;
    }
  }

  @override
  Future<void> toggleFavorite(String id) async {
    final cached = await localDataSource.readFromDisk();
    final index = cached.indexWhere((p) => p.id == id);
    if (index != -1) {
      final current = cached[index];
      cached[index] = current.copyWith(isFavorite: !current.isFavorite);
      await localDataSource.saveToDisk(cached);
      memoryCache.put(cached);
    }
  }

  @override
  Future<void> deletePost(String id) async {
    await localDataSource.deleteFromDisk(id);
    memoryCache.invalidate();
  }

  @override
  void clearMemoryCache() {
    memoryCache.invalidate();
  }
}

