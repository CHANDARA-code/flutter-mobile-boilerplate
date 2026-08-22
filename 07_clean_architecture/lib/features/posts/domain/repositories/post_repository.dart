import '../entities/post.dart';

/// Domain Post Repository Contract
abstract class PostRepository {
  Future<List<Post>> getPosts({bool forceRefresh = false});
  Future<Post> createPost(String title, String body, String author);
  Future<void> toggleFavorite(String id);
  Future<void> deletePost(String id);
}
