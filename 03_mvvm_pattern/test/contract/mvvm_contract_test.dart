import 'package:flutter_test/flutter_test.dart';
import 'package:mvvm_pattern/models/post_model.dart';
import 'package:mvvm_pattern/repositories/post_repository.dart';
import 'package:mvvm_pattern/view_models/post_view_model.dart';

/// Secondary in-memory repository to test dependency inversion.
class SecondaryPostRepository implements PostRepository {
  final List<PostModel> items = [
    PostModel(
      id: 'secondary_1',
      title: 'Secondary Repo Post',
      body: 'Testing repository decoupling',
      author: 'Contract Architect',
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: 'Secondary In-Memory',
    ),
  ];

  @override
  Future<List<PostModel>> fetchPosts({bool forceRefresh = false}) async {
    return List.unmodifiable(items);
  }

  @override
  Future<PostModel> createPost({
    required String title,
    required String body,
    required String author,
    String? dataSourceOrigin,
  }) async {
    final post = PostModel(
      id: 'sec_${items.length + 1}',
      title: title,
      body: body,
      author: author,
      createdAt: DateTime.now(),
      dataSourceOrigin: dataSourceOrigin ?? 'Secondary',
    );
    items.insert(0, post);
    return post;
  }

  @override
  Future<PostModel> toggleFavorite(String id) async {
    final idx = items.indexWhere((p) => p.id == id);
    final updated = items[idx].copyWith(isFavorite: !items[idx].isFavorite);
    items[idx] = updated;
    return updated;
  }

  @override
  Future<void> deletePost(String id) async {
    items.removeWhere((p) => p.id == id);
  }
}

void main() {
  group('MVVM Architectural Contract & Dependency Inversion Tests (R3)', () {
    test('PostViewModel depends strictly on abstract PostRepository interface', () async {
      final secondaryRepo = SecondaryPostRepository();
      final vm = PostViewModel(repository: secondaryRepo);

      expect(vm.repository, isA<PostRepository>());

      await vm.loadPosts();
      expect(vm.posts.length, 1);
      expect(vm.posts.first.title, 'Secondary Repo Post');
      expect(vm.posts.first.dataSourceOrigin, 'Secondary In-Memory');

      vm.dispose();
    });

    test('PostViewModel encapsulates state and does not depend on BuildContext', () async {
      final vm = PostViewModel();

      expect(vm.posts, isEmpty);
      await vm.loadPosts();
      expect(vm.posts, isNotEmpty);

      vm.setSearchQuery('Reactive');
      expect(vm.filteredPosts.length, 1);

      vm.dispose();
    });
  });
}
