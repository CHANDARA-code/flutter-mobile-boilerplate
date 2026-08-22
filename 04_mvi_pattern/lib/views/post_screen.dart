import 'package:flutter/material.dart';
import '../mvi/post_intent.dart';
import '../mvi/post_state.dart';
import '../mvi/post_store.dart';

/// PostScreen displays UI bound reactively to [PostStore] via [ValueListenableBuilder].
class PostScreen extends StatefulWidget {
  final PostStore store;

  const PostScreen({super.key, required this.store});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.store.value.status == PostStatus.initial) {
      widget.store.processIntent(const LoadPostsIntent());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCreatePostDialog(BuildContext context) {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    final authorController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Create New Post'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  key: const Key('create_post_title_field'),
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('create_post_body_field'),
                  controller: bodyController,
                  decoration: const InputDecoration(labelText: 'Body'),
                  maxLines: 3,
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('create_post_author_field'),
                  controller: authorController,
                  decoration: const InputDecoration(labelText: 'Author'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              key: const Key('cancel_create_button'),
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              key: const Key('submit_create_button'),
              onPressed: () {
                final title = titleController.text.trim();
                final body = bodyController.text.trim();
                final author = authorController.text.trim();
                if (title.isNotEmpty && body.isNotEmpty && author.isNotEmpty) {
                  widget.store.processIntent(
                    CreatePostIntent(title: title, body: body, author: author),
                  );
                  Navigator.of(dialogContext).pop();
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MVI Posts', key: Key('app_title')),
        elevation: 2,
      ),
      body: ValueListenableBuilder<PostState>(
        valueListenable: widget.store,
        builder: (context, state, child) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextField(
                  key: const Key('search_text_field'),
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search posts...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            key: const Key('clear_search_button'),
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              widget.store.processIntent(const SearchPostsIntent(''));
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: (query) {
                    widget.store.processIntent(SearchPostsIntent(query));
                  },
                ),
              ),
              if (state.status == PostStatus.failure)
                Container(
                  key: const Key('error_banner'),
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade400),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.errorMessage ?? 'An error occurred',
                          key: const Key('error_message_text'),
                          style: TextStyle(color: Colors.red.shade900),
                        ),
                      ),
                      ElevatedButton(
                        key: const Key('retry_button'),
                        onPressed: () {
                          widget.store.processIntent(const RetryIntent());
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (state.status == PostStatus.loading && state.posts.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(
                          key: Key('loading_indicator'),
                        ),
                      );
                    }

                    final filtered = state.filteredPosts;
                    if (filtered.isEmpty) {
                      return const Center(
                        child: Text(
                          'No posts found',
                          key: Key('empty_state_text'),
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        await widget.store.processIntent(
                          const LoadPostsIntent(forceRefresh: true),
                        );
                      },
                      child: ListView.separated(
                        key: const Key('post_list_view'),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final post = filtered[index];
                          return Card(
                            key: Key('post_card_${post.id}'),
                            elevation: 1.5,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          post.title,
                                          key: Key('post_title_${post.id}'),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        key: Key('favorite_button_${post.id}'),
                                        icon: Icon(
                                          post.isFavorite
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          key: Key('favorite_icon_${post.id}'),
                                          color: post.isFavorite ? Colors.red : null,
                                        ),
                                        onPressed: () {
                                          widget.store.processIntent(
                                            ToggleFavoriteIntent(post.id),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    post.body,
                                    key: Key('post_body_${post.id}'),
                                    style: TextStyle(
                                      color: Colors.grey.shade800,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'By ${post.author}',
                                        key: Key('post_author_${post.id}'),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontStyle: FontStyle.italic,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      Text(
                                        post.dataSourceOrigin,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.blueGrey.shade400,
                                        ),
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
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('create_post_fab'),
        onPressed: () => _showCreatePostDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
