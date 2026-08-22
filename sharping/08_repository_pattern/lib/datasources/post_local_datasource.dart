import '../models/post_model.dart';

/// L2 Cache: Persistent Local Database (simulating SQLite / SharedPreferences)
class PostLocalDataSource {
  final List<PostModel> _persistedDiskStorage = [];

  Future<List<PostModel>> readFromDisk() async {
    await Future<void>.delayed(const Duration(milliseconds: 150)); // Simulating disk I/O
    return _persistedDiskStorage
        .map((p) => p.copyWith(dataSourceOrigin: '💾 Local Disk DB (L2)'))
        .toList();
  }

  Future<void> saveToDisk(List<PostModel> posts) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    _persistedDiskStorage.clear();
    _persistedDiskStorage.addAll(posts);
  }

  Future<void> insertPostToDisk(PostModel post) async {
    _persistedDiskStorage.insert(0, post);
  }

  Future<void> deleteFromDisk(String id) async {
    _persistedDiskStorage.removeWhere((p) => p.id == id);
  }
}

