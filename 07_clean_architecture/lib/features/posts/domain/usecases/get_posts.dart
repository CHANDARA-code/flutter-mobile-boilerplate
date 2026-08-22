import '../entities/post.dart';
import '../repositories/post_repository.dart';

/// UseCase to retrieve posts from repository
class GetPostsUseCase {
  final PostRepository repository;

  GetPostsUseCase(this.repository);

  Future<List<Post>> call({bool forceRefresh = false}) async {
    return await repository.getPosts(forceRefresh: forceRefresh);
  }
}
