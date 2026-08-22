import '../entities/post.dart';
import '../repositories/post_repository.dart';

/// UseCase to create a new post via repository
class CreatePostUseCase {
  final PostRepository repository;

  CreatePostUseCase(this.repository);

  Future<Post> call(String title, String body, String author) async {
    if (title.trim().isEmpty) {
      throw ArgumentError('Post title cannot be empty');
    }
    if (body.trim().isEmpty) {
      throw ArgumentError('Post body cannot be empty');
    }
    final effectiveAuthor = author.trim().isEmpty ? 'Anonymous' : author.trim();
    return await repository.createPost(title.trim(), body.trim(), effectiveAuthor);
  }
}
