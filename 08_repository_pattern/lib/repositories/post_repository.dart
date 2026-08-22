import '../models/post_model.dart';

/// Abstract contract for Post Repository coordinating multi-tier caching
abstract class PostRepository {
  bool get isOnline;
  set isOnline(bool value);

  Future<List<PostModel>> getPosts({bool forceRefresh = false});
  Future<PostModel> createPost(String title, String body, String author);
  Future<void> toggleFavorite(String id);
  Future<void> deletePost(String id);
  void clearMemoryCache();
}
