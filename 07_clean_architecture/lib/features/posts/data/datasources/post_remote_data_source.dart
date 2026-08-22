import '../models/post_model.dart';

/// Contract for remote API data operations
abstract class PostRemoteDataSource {
  Future<List<PostModel>> fetchPosts();
  Future<PostModel> createPost(String title, String body, String author);
}

/// Simulated Remote Data Source implementation
class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  final List<PostModel> _remoteDatabase = [
    PostModel(
      id: 'clean_101',
      title: 'Clean Architecture Principles',
      body: 'Separation of concerns is maintained with independent Domain, Data, and Presentation layers.',
      author: 'Robert C. Martin',
      isFavorite: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      dataSourceOrigin: '🌐 Remote Cloud API (L3)',
    ),
    PostModel(
      id: 'clean_102',
      title: 'Domain Layer Purity',
      body: 'The domain layer contains zero framework dependencies, ensuring high testability and longevity.',
      author: 'Uncle Bob',
      isFavorite: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      dataSourceOrigin: '🌐 Remote Cloud API (L3)',
    ),
    PostModel(
      id: 'clean_103',
      title: 'UseCases as Business Rules',
      body: 'Every application specific business rule is encapsulated within single-purpose UseCases.',
      author: 'Martin Fowler',
      isFavorite: false,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      dataSourceOrigin: '🌐 Remote Cloud API (L3)',
    ),
  ];

  @override
  Future<List<PostModel>> fetchPosts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _remoteDatabase.map((p) => p.copyWith()).toList();
  }

  @override
  Future<PostModel> createPost(String title, String body, String author) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final newPost = PostModel(
      id: 'clean_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      author: author,
      createdAt: DateTime.now(),
      dataSourceOrigin: '🌐 Remote Cloud API (L3)',
    );
    _remoteDatabase.insert(0, newPost);
    return newPost;
  }
}
