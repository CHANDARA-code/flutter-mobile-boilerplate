import 'package:flutter/material.dart';
import '../../core/modular_core.dart';
import '../auth/auth_module.dart';

// --- Post Model ---
class PostItem {
  final String id;
  final String title;
  final String body;
  final String author;
  final bool isFavorite;
  final DateTime createdAt;

  const PostItem({
    required this.id,
    required this.title,
    required this.body,
    required this.author,
    this.isFavorite = false,
    required this.createdAt,
  });

  PostItem copyWith({
    String? id,
    String? title,
    String? body,
    String? author,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return PostItem(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      author: author ?? this.author,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          body == other.body &&
          author == other.author &&
          isFavorite == other.isFavorite &&
          createdAt == other.createdAt;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      body.hashCode ^
      author.hashCode ^
      isFavorite.hashCode ^
      createdAt.hashCode;
}

// --- Post Service ---
class PostService extends ChangeNotifier {
  final List<PostItem> _posts = [
    PostItem(
      id: 'mod_1',
      title: 'Modular Architecture in Flutter',
      body: 'Decoupled feature modules communicate solely through DI containers and dynamic routers.',
      author: 'Martin Fowler',
      isFavorite: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    PostItem(
      id: 'mod_2',
      title: 'Feature-as-a-Module Isolation',
      body: 'AuthModule, PostsModule, and ProfileModule develop and scale independently.',
      author: 'Uncle Bob',
      isFavorite: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    PostItem(
      id: 'mod_3',
      title: 'Dynamic Route Table Registry',
      body: 'Modules register their route paths dynamically without hardcoded global switch statements.',
      author: 'Eric Evans',
      isFavorite: false,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  String _searchQuery = '';
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  List<PostItem> get allPosts => List.unmodifiable(_posts);

  List<PostItem> get posts {
    if (_searchQuery.trim().isEmpty) {
      return List.unmodifiable(_posts);
    }
    final q = _searchQuery.toLowerCase();
    return _posts.where((p) {
      return p.title.toLowerCase().contains(q) ||
          p.body.toLowerCase().contains(q) ||
          p.author.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> fetchPosts() async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 200));
    _isLoading = false;
    notifyListeners();
  }

  Future<PostItem> createPost(String title, String body, String author) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final newPost = PostItem(
      id: 'mod_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      author: author.isEmpty ? 'Anonymous' : author,
      createdAt: DateTime.now(),
    );
    _posts.insert(0, newPost);
    notifyListeners();
    return newPost;
  }

  void toggleFavorite(String id) {
    final index = _posts.indexWhere((p) => p.id == id);
    if (index != -1) {
      final current = _posts[index];
      _posts[index] = current.copyWith(isFavorite: !current.isFavorite);
      notifyListeners();
    }
  }

  void deletePost(String id) {
    _posts.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }
}

// --- Posts Feed Screen ---
class PostsFeedScreen extends StatefulWidget {
  const PostsFeedScreen({super.key});

  @override
  State<PostsFeedScreen> createState() => _PostsFeedScreenState();
}

class _PostsFeedScreenState extends State<PostsFeedScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCreatePostDialog(PostService postService) {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    final authorController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Post in Modular Feed'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('create_title_field'),
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('create_author_field'),
                controller: authorController,
                decoration: const InputDecoration(labelText: 'Author', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('create_body_field'),
                controller: bodyController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Content', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            key: const Key('submit_create_post_button'),
            onPressed: () async {
              if (titleController.text.trim().isNotEmpty && bodyController.text.trim().isNotEmpty) {
                await postService.createPost(
                  titleController.text.trim(),
                  bodyController.text.trim(),
                  authorController.text.trim(),
                );
                if (mounted) {
                  Navigator.pop(ctx);
                }
              }
            },
            child: const Text('Publish Post'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final postService = ModularContainer().get<PostService>();

    return AnimatedBuilder(
      animation: postService,
      builder: (context, _) {
        final posts = postService.posts;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Posts Feed Module'),
            actions: [
              IconButton(
                key: const Key('profile_nav_button'),
                icon: const Icon(Icons.person),
                tooltip: 'Profile',
                onPressed: () => ModularRouter.navigateTo(context, '/profile'),
              ),
              IconButton(
                key: const Key('logout_button'),
                icon: const Icon(Icons.logout),
                tooltip: 'Logout',
                onPressed: () {
                  if (ModularContainer().isRegistered<AuthService>()) {
                    ModularContainer().get<AuthService>().logout();
                  }
                  ModularRouter.navigateAndReplace(context, '/auth/login');
                },
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            key: const Key('create_post_fab'),
            onPressed: () => _showCreatePostDialog(postService),
            tooltip: 'Create Post',
            child: const Icon(Icons.add),
          ),
          body: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextField(
                  key: const Key('post_search_field'),
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search feed posts...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              postService.clearSearch();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  onChanged: (val) => postService.search(val),
                ),
              ),

              // Posts List
              Expanded(
                child: posts.isEmpty
                    ? Center(
                        child: Text(
                          postService.searchQuery.isNotEmpty
                              ? 'No posts matching "${postService.searchQuery}".'
                              : 'No posts available in modular feed.',
                          style: const TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(12),
                        itemCount: posts.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final post = posts[index];
                          return Card(
                            key: Key('post_card_${post.id}'),
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: Padding(
                              padding: const EdgeInsets.all(14.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          post.title,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                      ),
                                      IconButton(
                                        key: Key('favorite_button_${post.id}'),
                                        icon: Icon(
                                          post.isFavorite ? Icons.favorite : Icons.favorite_border,
                                          color: post.isFavorite ? Colors.red : null,
                                        ),
                                        onPressed: () => postService.toggleFavorite(post.id),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(post.body, style: TextStyle(color: Colors.grey.shade800, height: 1.3)),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'By ${post.author}',
                                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                      ),
                                      const Chip(
                                        label: Text('PostsModule', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// --- Posts Module Definition ---
class PostsModule implements AppModuleContract {
  @override
  void registerDependencies(ModularContainer container) {
    container.registerSingleton<PostService>(PostService());
  }

  @override
  void registerRoutes(ModularRouter router) {
    router.registerRoute('/posts/feed', (context, args) => const PostsFeedScreen());
  }
}
