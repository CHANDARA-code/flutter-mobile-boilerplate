import 'package:flutter/material.dart';
import '../controllers/post_controller.dart';

/// Presentation View: Clean Architecture Posts Screen
class CleanPostScreen extends StatefulWidget {
  final CleanPostController controller;

  const CleanPostScreen({super.key, required this.controller});

  @override
  State<CleanPostScreen> createState() => _CleanPostScreenState();
}

class _CleanPostScreenState extends State<CleanPostScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.controller.allPosts.isEmpty) {
      widget.controller.fetchPosts();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCreatePostDialog() {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    final authorController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create New Post'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('create_title_field'),
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('create_author_field'),
                controller: authorController,
                decoration: const InputDecoration(
                  labelText: 'Author',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('create_body_field'),
                controller: bodyController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Content',
                  border: OutlineInputBorder(),
                ),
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
              if (titleController.text.trim().isNotEmpty &&
                  bodyController.text.trim().isNotEmpty) {
                await widget.controller.createPost(
                  titleController.text.trim(),
                  bodyController.text.trim(),
                  authorController.text.trim().isEmpty
                      ? 'Anonymous'
                      : authorController.text.trim(),
                );
                if (mounted) {
                  Navigator.pop(ctx);
                }
              }
            },
            child: const Text('Create Post'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final posts = ctrl.posts;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Clean Architecture Posts'),
            actions: [
              IconButton(
                key: const Key('refresh_posts_button'),
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh Posts',
                onPressed: () => ctrl.fetchPosts(forceRefresh: true),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            key: const Key('create_post_fab'),
            onPressed: _showCreatePostDialog,
            tooltip: 'Create Post',
            child: const Icon(Icons.add),
          ),
          body: Column(
            children: [
              // Search Filter Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: TextField(
                  key: const Key('post_search_field'),
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search posts by title, body, author...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              ctrl.clearSearch();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onChanged: (value) => ctrl.filterPosts(value),
                ),
              ),

              // Main Body Content
              Expanded(
                child: _buildContent(ctrl, posts),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(CleanPostController ctrl, List posts) {
    if (ctrl.isLoading && ctrl.allPosts.isEmpty) {
      return const Center(
        key: Key('loading_indicator'),
        child: CircularProgressIndicator(),
      );
    }

    if (ctrl.errorMessage != null && ctrl.allPosts.isEmpty) {
      return Center(
        key: const Key('error_view'),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(
                ctrl.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                key: const Key('retry_button'),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                onPressed: () => ctrl.fetchPosts(forceRefresh: true),
              ),
            ],
          ),
        ),
      );
    }

    if (posts.isEmpty) {
      return Center(
        child: Text(
          ctrl.searchQuery.isNotEmpty
              ? 'No posts match "${ctrl.searchQuery}".'
              : 'No posts available.',
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ctrl.fetchPosts(forceRefresh: true),
      child: ListView.separated(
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
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      IconButton(
                        key: Key('favorite_button_${post.id}'),
                        icon: Icon(
                          post.isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: post.isFavorite ? Colors.red : null,
                        ),
                        onPressed: () => ctrl.toggleFavorite(post.id),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    post.body,
                    style: TextStyle(color: Colors.grey.shade800, height: 1.3),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'By ${post.author}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      Chip(
                        label: Text(
                          post.dataSourceOrigin,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: Colors.purple.shade50,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
