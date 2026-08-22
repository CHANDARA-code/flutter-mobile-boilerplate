import '../../../../core/error/failures.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/post_local_data_source.dart';
import '../datasources/post_remote_data_source.dart';
import '../models/post_model.dart';

/// Concrete implementation of Domain PostRepository contract
class PostRepositoryImpl implements PostRepository {
  final PostRemoteDataSource remoteDataSource;
  final PostLocalDataSource localDataSource;

  PostRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<Post>> getPosts({bool forceRefresh = false}) async {
    // 1. If not forcing refresh, check local cache first
    if (!forceRefresh) {
      try {
        final cached = await localDataSource.getLastPosts();
        if (cached.isNotEmpty) {
          return cached;
        }
      } catch (_) {
        // Continue to remote fetch on cache read issue
      }
    }

    // 2. Fetch from Remote
    try {
      final remotePosts = await remoteDataSource.fetchPosts();
      await localDataSource.cachePosts(remotePosts);
      return remotePosts;
    } catch (e) {
      // 3. Fallback to Local Cache on network/server failure
      try {
        final cached = await localDataSource.getLastPosts();
        if (cached.isNotEmpty) {
          return cached;
        }
      } catch (_) {}

      // If both remote and local fail
      throw ServerFailure('Unable to fetch posts: ${e.toString()}');
    }
  }

  @override
  Future<Post> createPost(String title, String body, String author) async {
    try {
      final createdModel = await remoteDataSource.createPost(title, body, author);
      await localDataSource.insertPost(createdModel);
      return createdModel;
    } catch (e) {
      // Fallback: persist locally as offline post if remote creation fails
      final localModel = PostModel(
        id: 'local_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        body: body,
        author: author,
        createdAt: DateTime.now(),
        dataSourceOrigin: '💾 Local Cache (Offline)',
      );
      await localDataSource.insertPost(localModel);
      return localModel;
    }
  }

  @override
  Future<void> toggleFavorite(String id) async {
    final cached = await localDataSource.getLastPosts();
    final index = cached.indexWhere((p) => p.id == id);
    if (index != -1) {
      final current = cached[index];
      cached[index] = current.copyWith(isFavorite: !current.isFavorite);
      await localDataSource.cachePosts(cached);
    }
  }

  @override
  Future<void> deletePost(String id) async {
    await localDataSource.deletePost(id);
  }
}
