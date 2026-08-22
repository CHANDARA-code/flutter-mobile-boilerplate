import '../models/post_model.dart';

/// L3 Cache: Remote Cloud Network (simulating REST API / Dio)
class PostRemoteDataSource {
  Future<List<PostModel>> fetchFromApi() async {
    await Future<void>.delayed(const Duration(milliseconds: 700)); // Network latency

    return [
      PostModel(
        id: '701',
        title: 'Multi-Tier Caching in Repository Pattern',
        body: 'The repository coordinates L1 RAM, L2 Local Disk, and L3 Cloud endpoints transparently.',
        author: 'Martin Fowler',
        isFavorite: true,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        dataSourceOrigin: '🌐 Remote Cloud API (L3)',
      ),
      PostModel(
        id: '702',
        title: 'Offline-First Synchronization',
        body: 'When network is disconnected, repository falls back to SQLite disk cache with zero UI crashes.',
        author: 'Addy Osmani',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        dataSourceOrigin: '🌐 Remote Cloud API (L3)',
      ),
      PostModel(
        id: '703',
        title: 'Single Source of Truth',
        body: 'UI widgets never communicate directly with HTTP clients or SQLite queries.',
        author: 'Eric Evans',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        dataSourceOrigin: '🌐 Remote Cloud API (L3)',
      ),
    ];
  }

  Future<PostModel> createOnApi(String title, String body, String author) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return PostModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      body: body,
      author: author,
      createdAt: DateTime.now(),
      dataSourceOrigin: '🌐 Remote Cloud API (L3)',
    );
  }
}

