import '../models/post_model.dart';

/// Contract for local caching data operations
abstract class PostLocalDataSource {
  Future<List<PostModel>> getLastPosts();
  Future<void> cachePosts(List<PostModel> posts);
  Future<void> insertPost(PostModel post);
  Future<void> deletePost(String id);
  Future<void> clearCache();
}

/// Simulated Local Data Source (Memory/Disk Cache)
class PostLocalDataSourceImpl implements PostLocalDataSource {
  final List<PostModel> _cachedStorage = [];

  @override
  Future<List<PostModel>> getLastPosts() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return _cachedStorage
        .map((p) => p.copyWith(dataSourceOrigin: '💾 Local Cache'))
        .toList();
  }

  @override
  Future<void> cachePosts(List<PostModel> posts) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _cachedStorage.clear();
    _cachedStorage.addAll(posts);
  }

  @override
  Future<void> insertPost(PostModel post) async {
    await Future.delayed(const Duration(milliseconds: 20));
    _cachedStorage.insert(0, post);
  }

  @override
  Future<void> deletePost(String id) async {
    await Future.delayed(const Duration(milliseconds: 20));
    _cachedStorage.removeWhere((p) => p.id == id);
  }

  @override
  Future<void> clearCache() async {
    _cachedStorage.clear();
  }
}
